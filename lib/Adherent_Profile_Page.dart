// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       print('Résultat de getSubscriptionsByAdherentId: $subscriptions'); // Log détaillé
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e'); // Log de l'erreur
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.parse(subscription['startDate'].toString());
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.parse(subscription['endDate'].toString());
//     return endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Future<void> _navigateToEditAdherent() async {
//     final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//     final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//     final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//     final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//     final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text('Modifier les informations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: nomController,
//                   decoration: const InputDecoration(labelText: 'Nom *'),
//                 ),
//                 TextField(
//                   controller: prenomController,
//                   decoration: const InputDecoration(labelText: 'Prénom *'),
//                 ),
//                 TextField(
//                   controller: matriculeController,
//                   decoration: const InputDecoration(labelText: 'Matricule'),
//                   enabled: false,
//                 ),
//                 TextField(
//                   controller: telephoneController,
//                   decoration: const InputDecoration(labelText: 'Téléphone'),
//                   keyboardType: TextInputType.phone,
//                 ),
//                 TextField(
//                   controller: emailController,
//                   decoration: const InputDecoration(labelText: 'Email *'),
//                   keyboardType: TextInputType.emailAddress,
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor)),
//             ),
//             TextButton(
//               onPressed: () async {
//                 if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires')),
//                   );
//                   return;
//                 }
//                 final updatedAdherent = {
//                   'nom': nomController.text.trim(),
//                   'prenom': prenomController.text.trim(),
//                   'matricule': matriculeController.text.trim(),
//                   'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                   'email': emailController.text.trim(),
//                 };
//                 try {
//                   await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                   Navigator.pop(context);
//                   _loadData(); // Rafraîchir les données
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Erreur lors de la mise à jour: $e')),
//                   );
//                 }
//               },
//               child: Text('Enregistrer', style: GoogleFonts.poppins(color: AppColors.accentColor)),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildInfoSection() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Informations Personnelles',
//               style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textColor),
//             ),
//             const SizedBox(height: 16),
//             _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//             _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//             _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//             _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//             _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//             _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//                 ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//                 : 'Non spécifiée'),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: _isLoading ? null : _navigateToEditAdherent,
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentColor,
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                 padding: const EdgeInsets.symmetric(vertical: 10),
//               ),
//               child: Text('Éditer', style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.primaryColor, size: 20),
//           const SizedBox(width: 12),
//           Text('$label:', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor)),
//           const SizedBox(width: 8),
//           Expanded(child: Text(value, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500))),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       color: isActive ? Colors.green[50] : Colors.red[50],
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Row(
//           children: [
//             Icon(
//               isActive ? Icons.check_circle : Icons.cancel,
//               color: isActive ? Colors.green : Colors.red,
//               size: 28,
//             ),
//             const SizedBox(width: 16),
//             Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: isActive ? Colors.green : Colors.red),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     if (_subscriptionHistory.isEmpty) {
//       return Card(
//         elevation: 4,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Text(
//             'Aucun historique de subscription',
//             style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
//           ),
//         ),
//       );
//     }

//     final validHistory = _subscriptionHistory.where((entry) {
//       return entry['mois'] != null && entry['subscriptionType'] != null && entry['startDate'] != null && entry['endDate'] != null && entry['group'] != null;
//     }).toList();

//     if (validHistory.isEmpty) {
//       return Card(
//         elevation: 4,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Text(
//             'Aucun historique de subscription valide',
//             style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
//           ),
//         ),
//       );
//     }

//     validHistory.sort((a, b) {
//       final dateA = a['endDate'] is Timestamp
//           ? (a['endDate'] as Timestamp).toDate()
//           : DateTime.parse(a['endDate'].toString());
//       final dateB = b['endDate'] is Timestamp
//           ? (b['endDate'] as Timestamp).toDate()
//           : DateTime.parse(b['endDate'].toString());
//       return dateB.compareTo(dateA); // Tri décroissant
//     });

//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Historique des Subscriptions',
//               style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textColor),
//             ),
//             const SizedBox(height: 12),
//             ListView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: validHistory.length,
//               itemBuilder: (context, index) {
//                 final entry = validHistory[index];
//                 final startDate = entry['startDate'] is Timestamp
//                     ? (entry['startDate'] as Timestamp).toDate().toLocal()
//                     : DateTime.parse(entry['startDate'].toString()).toLocal();
//                 final endDate = entry['endDate'] is Timestamp
//                     ? (entry['endDate'] as Timestamp).toDate().toLocal()
//                     : DateTime.parse(entry['endDate'].toString()).toLocal();
//                 return Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 8.0),
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(8),
//                       boxShadow: [
//                         BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2)),
//                       ],
//                     ),
//                     child: ListTile(
//                       contentPadding: const EdgeInsets.all(12),
//                       title: Text(
//                         '${entry['mois'] ?? 'Inconnu'} - ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                         style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
//                       ),
//                       subtitle: Text(
//                         'Du ${DateFormat('dd/MM/yyyy').format(startDate)} au ${DateFormat('dd/MM/yyyy').format(endDate)}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       trailing: Text(
//                         'Groupe: ${entry['group'] ?? 'Non spécifié'}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: AppColors.primaryColor,
//         elevation: 0,
//         centerTitle: true,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.primaryColor))
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildInfoSection(),
//                   const SizedBox(height: 24),
//                   _buildSubscriptionStatusSection(),
//                   const SizedBox(height: 24),
//                   _buildSubscriptionHistorySection(),
//                 ],
//               ),
//             ),
//     );
//   }
// }


// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = []; // Liste des groupes

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       final groups = await dbService.getAllGroupes() ?? [];
//       print('Groupes chargés: $groups'); // Log pour vérifier les groupes
//       print('Subscriptions chargées: $subscriptions'); // Log pour vérifier les subscriptions
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _groups = groups;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString());
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString());
//     return endDate != null && endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Widget _buildInfoSection() {
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Informations Personnelles',
//               style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textColor),
//             ),
//             const SizedBox(height: 16),
//             _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//             _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//             _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//             _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//             _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//             _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//                 ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//                 : 'Non spécifiée'),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: _isLoading ? null : () async {
//                 final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//                 final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//                 final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//                 final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//                 final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//                 await showDialog(
//                   context: context,
//                   builder: (context) {
//                     return AlertDialog(
//                       title: Text('Modifier les informations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
//                       content: SingleChildScrollView(
//                         child: Column(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             TextField(
//                               controller: nomController,
//                               decoration: const InputDecoration(labelText: 'Nom *'),
//                             ),
//                             TextField(
//                               controller: prenomController,
//                               decoration: const InputDecoration(labelText: 'Prénom *'),
//                             ),
//                             TextField(
//                               controller: matriculeController,
//                               decoration: const InputDecoration(labelText: 'Matricule'),
//                               enabled: false,
//                             ),
//                             TextField(
//                               controller: telephoneController,
//                               decoration: const InputDecoration(labelText: 'Téléphone'),
//                               keyboardType: TextInputType.phone,
//                             ),
//                             TextField(
//                               controller: emailController,
//                               decoration: const InputDecoration(labelText: 'Email *'),
//                               keyboardType: TextInputType.emailAddress,
//                             ),
//                           ],
//                         ),
//                       ),
//                       actions: [
//                         TextButton(
//                           onPressed: () => Navigator.pop(context),
//                           child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor)),
//                         ),
//                         TextButton(
//                           onPressed: () async {
//                             if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires')),
//                               );
//                               return;
//                             }
//                             final updatedAdherent = {
//                               'nom': nomController.text.trim(),
//                               'prenom': prenomController.text.trim(),
//                               'matricule': matriculeController.text.trim(),
//                               'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                               'email': emailController.text.trim(),
//                             };
//                             try {
//                               await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                               Navigator.pop(context);
//                               _loadData(); // Rafraîchir les données
//                             } catch (e) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(content: Text('Erreur lors de la mise à jour: $e')),
//                               );
//                             }
//                           },
//                           child: Text('Enregistrer', style: GoogleFonts.poppins(color: AppColors.accentColor)),
//                         ),
//                       ],
//                     );
//                   },
//                 );
//               },
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentColor,
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                 padding: const EdgeInsets.symmetric(vertical: 10),
//               ),
//               child: Text('Éditer', style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.primaryColor, size: 20),
//           const SizedBox(width: 12),
//           Text('$label:', style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor)),
//           const SizedBox(width: 8),
//           Expanded(child: Text(value, style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500))),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       color: isActive ? Colors.green[50] : Colors.red[50],
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Row(
//           children: [
//             Icon(
//               isActive ? Icons.check_circle : Icons.cancel,
//               color: isActive ? Colors.green : Colors.red,
//               size: 28,
//             ),
//             const SizedBox(width: 16),
//             Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.w500, color: isActive ? Colors.green : Colors.red),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     if (_subscriptionHistory.isEmpty) {
//       return Card(
//         elevation: 4,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Text(
//             'Aucun historique de subscription',
//             style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
//           ),
//         ),
//       );
//     }

//     final validHistory = _subscriptionHistory.where((entry) {
//       return entry['mois'] != null && entry['subscriptionType'] != null && entry['startDate'] != null && entry['endDate'] != null && entry['group'] != null;
//     }).toList();

//     if (validHistory.isEmpty) {
//       return Card(
//         elevation: 4,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         child: Padding(
//           padding: const EdgeInsets.all(16.0),
//           child: Text(
//             'Aucun historique de subscription valide',
//             style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
//           ),
//         ),
//       );
//     }

//     validHistory.sort((a, b) {
//       final dateA = a['endDate'] is Timestamp
//           ? (a['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(a['endDate'].toString());
//       final dateB = b['endDate'] is Timestamp
//           ? (b['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(b['endDate'].toString());
//       return dateB?.compareTo(dateA ?? DateTime.now()) ?? 0; // Tri décroissant avec gestion des null
//     });

//     return Card(
//       elevation: 4,
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//       child: Padding(
//         padding: const EdgeInsets.all(16.0),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text(
//               'Historique des Subscriptions',
//               style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textColor),
//             ),
//             const SizedBox(height: 12),
//             ListView.builder(
//               shrinkWrap: true,
//               physics: const NeverScrollableScrollPhysics(),
//               itemCount: validHistory.length,
//               itemBuilder: (context, index) {
//                 final entry = validHistory[index];
//                 final startDate = entry['startDate'] is Timestamp
//                     ? (entry['startDate'] as Timestamp).toDate().toLocal()
//                     : DateTime.tryParse(entry['startDate'].toString())?.toLocal();
//                 final endDate = entry['endDate'] is Timestamp
//                     ? (entry['endDate'] as Timestamp).toDate().toLocal()
//                     : DateTime.tryParse(entry['endDate'].toString())?.toLocal();
//                 final groupId = entry['group'] as String?;
//                 final groupName = _getGroupNameFromId(groupId);

//                 if (startDate == null || endDate == null) return const SizedBox.shrink(); // Éviter les erreurs

//                 return Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 8.0),
//                   child: Container(
//                     decoration: BoxDecoration(
//                       color: Colors.white,
//                       borderRadius: BorderRadius.circular(8),
//                       boxShadow: [
//                         BoxShadow(color: Colors.black12, blurRadius: 4, offset: const Offset(0, 2)),
//                       ],
//                     ),
//                     child: ListTile(
//                       contentPadding: const EdgeInsets.all(12),
//                       title: Row(
//                         children: [
//                           Text(
//                             '${entry['mois'] ?? 'Inconnu'} - ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                             style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
//                           ),
//                         ],
//                       ),
//                       subtitle: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             'Du ${DateFormat('dd/MM/yyyy').format(startDate)} au ${DateFormat('dd/MM/yyyy').format(endDate)}',
//                             style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                           ),
//                           const SizedBox(height: 4),
//                           Text(
//                             'Groupe: ${groupName ?? 'Non spécifié'}',
//                             style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 );
//               },
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   String? _getGroupNameFromId(String? groupId) {
//     if (groupId == null) {
//       print('Group ID is null');
//       return null;
//     }
//     final group = _groups.firstWhere(
//       (g) => g['id'] == groupId,
//       orElse: () {
//         print('Aucun groupe trouvé pour ID: $groupId, groupes disponibles: $_groups');
//         return {'nom': null};
//       },
//     );
//     return group['nom'] as String?;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold),
//         ),
//         backgroundColor: AppColors.primaryColor,
//         elevation: 0,
//         centerTitle: true,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.primaryColor))
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildInfoSection(),
//                   const SizedBox(height: 24),
//                   _buildSubscriptionStatusSection(),
//                   const SizedBox(height: 24),
//                   _buildSubscriptionHistorySection(),
//                 ],
//               ),
//             ),
//     );
//   }
// }




// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       final groups = await dbService.getAllGroupes() ?? [];
//       print('Groupes chargés: $groups');
//       print('Subscriptions chargées: $subscriptions');
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _groups = groups;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString());
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString());
//     return endDate != null && endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Widget _buildInfoSection() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         gradient: const LinearGradient(
//           colors: [Color(0xFFE3F2FD), Colors.white],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black12,
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Informations Personnelles',
//                 style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
//               ),
//               IconButton(
//                 icon: const Icon(Icons.edit, color: Colors.blue),
//                 onPressed: _isLoading ? null : () async {
//                   final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//                   final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//                   final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//                   final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//                   final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//                   await showDialog(
//                     context: context,
//                     builder: (context) {
//                       return AlertDialog(
//                         title: Text('Modifier les informations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14)),
//                         content: SingleChildScrollView(
//                           child: Column(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               TextField(
//                                 controller: nomController,
//                                 decoration: const InputDecoration(labelText: 'Nom *'),
//                               ),
//                               TextField(
//                                 controller: prenomController,
//                                 decoration: const InputDecoration(labelText: 'Prénom *'),
//                               ),
//                               TextField(
//                                 controller: matriculeController,
//                                 decoration: const InputDecoration(labelText: 'Matricule'),
//                                 enabled: false,
//                               ),
//                               TextField(
//                                 controller: telephoneController,
//                                 decoration: const InputDecoration(labelText: 'Téléphone'),
//                                 keyboardType: TextInputType.phone,
//                               ),
//                               TextField(
//                                 controller: emailController,
//                                 decoration: const InputDecoration(labelText: 'Email *'),
//                                 keyboardType: TextInputType.emailAddress,
//                               ),
//                             ],
//                           ),
//                         ),
//                         actions: [
//                           TextButton(
//                             onPressed: () => Navigator.pop(context),
//                             child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12)),
//                           ),
//                           TextButton(
//                             onPressed: () async {
//                               if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires', style: GoogleFonts.poppins(fontSize: 12))),
//                                 );
//                                 return;
//                               }
//                               final updatedAdherent = {
//                                 'nom': nomController.text.trim(),
//                                 'prenom': prenomController.text.trim(),
//                                 'matricule': matriculeController.text.trim(),
//                                 'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                                 'email': emailController.text.trim(),
//                               };
//                               try {
//                                 await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                                 Navigator.pop(context);
//                                 _loadData();
//                               } catch (e) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                                 );
//                               }
//                             },
//                             child: Text('Enregistrer', style: GoogleFonts.poppins(color: AppColors.accentColor, fontSize: 12)),
//                           ),
//                         ],
//                       );
//                     },
//                   );
//                 },
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//               ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//               : 'Non spécifiée'),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: Colors.blue, size: 20),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               '$label:',
//               style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[700]),
//             ),
//           ),
//           Text(
//             value,
//             style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: isActive ? Colors.green[100] : Colors.red[100],
//         borderRadius: BorderRadius.circular(16),
//         gradient: LinearGradient(
//           colors: isActive ? [Colors.green[50]!, Colors.white] : [Colors.red[50]!, Colors.white],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black12,
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             isActive ? Icons.check_circle : Icons.cancel,
//             color: isActive ? Colors.green : Colors.red,
//             size: 28,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: isActive ? Colors.green : Colors.red),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     if (_subscriptionHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           gradient: const LinearGradient(
//             colors: [Color(0xFFE3F2FD), Colors.white],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black12,
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     final validHistory = _subscriptionHistory.where((entry) {
//       return entry['mois'] != null && entry['subscriptionType'] != null && entry['startDate'] != null && entry['endDate'] != null && entry['group'] != null;
//     }).toList();

//     if (validHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           borderRadius: BorderRadius.circular(16),
//           gradient: const LinearGradient(
//             colors: [Color(0xFFE3F2FD), Colors.white],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black12,
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription valide',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     validHistory.sort((a, b) {
//       final dateA = a['endDate'] is Timestamp
//           ? (a['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(a['endDate'].toString());
//       final dateB = b['endDate'] is Timestamp
//           ? (b['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(b['endDate'].toString());
//       return dateB?.compareTo(dateA ?? DateTime.now()) ?? 0;
//     });

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: BorderRadius.circular(16),
//         gradient: const LinearGradient(
//           colors: [Color(0xFFE3F2FD), Colors.white],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black12,
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Historique des Subscriptions',
//             style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87),
//           ),
//           const SizedBox(height: 8),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: validHistory.length,
//             itemBuilder: (context, index) {
//               final entry = validHistory[index];
//               final startDate = entry['startDate'] is Timestamp
//                   ? (entry['startDate'] as Timestamp).toDate().toLocal()
//                   : DateTime.tryParse(entry['startDate'].toString())?.toLocal();
//               final endDate = entry['endDate'] is Timestamp
//                   ? (entry['endDate'] as Timestamp).toDate().toLocal()
//                   : DateTime.tryParse(entry['endDate'].toString())?.toLocal();
//               final groupId = entry['group'] as String?;
//               final groupName = _getGroupNameFromId(groupId);

//               if (startDate == null || endDate == null) return const SizedBox.shrink();

//               return Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0),
//                 child: Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(16),
//                     gradient: const LinearGradient(
//                       colors: [Color(0xFFE3F2FD), Colors.white],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black12,
//                         blurRadius: 8,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         '${entry['mois'] ?? 'Inconnu'} - ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                         style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500),
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         'Du ${DateFormat('dd/MM/yyyy').format(startDate)} au ${DateFormat('dd/MM/yyyy').format(endDate)}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700]),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         groupName ?? 'Non spécifié',
//                         style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[700]),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   String? _getGroupNameFromId(String? groupId) {
//     if (groupId == null) {
//       print('Group ID is null');
//       return null;
//     }
//     final group = _groups.firstWhere(
//       (g) => g['id'] == groupId,
//       orElse: () {
//         print('Aucun groupe trouvé pour ID: $groupId, groupes disponibles: $_groups');
//         return {'nom': null};
//       },
//     );
//     return group['nom'] as String?;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         backgroundColor: AppColors.primaryColor,
//         elevation: 0,
//         centerTitle: true,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.primaryColor))
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildInfoSection(),
//                   const SizedBox(height: 20),
//                   _buildSubscriptionStatusSection(),
//                   const SizedBox(height: 20),
//                   _buildSubscriptionHistorySection(),
//                 ],
//               ),
//             ),
//     );
//   }
// }





/////////// new
///


// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       final groups = await dbService.getAllGroupes() ?? [];
//       print('Groupes chargés: $groups');
//       print('Subscriptions chargées: $subscriptions');
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _groups = groups;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString());
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString());
//     return endDate != null && endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Widget _buildInfoSection() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(16),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Informations Personnelles',
//                 style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//               ),
//               IconButton(
//                 icon: const Icon(Icons.edit, color: AppColors.accentColor),
//                 onPressed: _isLoading ? null : () async {
//                   final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//                   final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//                   final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//                   final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//                   final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//                   await showDialog(
//                     context: context,
//                     builder: (context) {
//                       return AlertDialog(
//                         title: Text('Modifier les informations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textColor)),
//                         content: SingleChildScrollView(
//                           child: Column(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               TextField(
//                                 controller: nomController,
//                                 decoration: InputDecoration(labelText: 'Nom *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                               ),
//                               TextField(
//                                 controller: prenomController,
//                                 decoration: InputDecoration(labelText: 'Prénom *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                               ),
//                               TextField(
//                                 controller: matriculeController,
//                                 decoration: InputDecoration(labelText: 'Matricule', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                 enabled: false,
//                               ),
//                               TextField(
//                                 controller: telephoneController,
//                                 decoration: InputDecoration(labelText: 'Téléphone', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                 keyboardType: TextInputType.phone,
//                               ),
//                               TextField(
//                                 controller: emailController,
//                                 decoration: InputDecoration(labelText: 'Email *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                 keyboardType: TextInputType.emailAddress,
//                               ),
//                             ],
//                           ),
//                         ),
//                         actions: [
//                           TextButton(
//                             onPressed: () => Navigator.pop(context),
//                             child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12)),
//                           ),
//                           TextButton(
//                             onPressed: () async {
//                               if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires', style: GoogleFonts.poppins(fontSize: 12))),
//                                 );
//                                 return;
//                               }
//                               final updatedAdherent = {
//                                 'nom': nomController.text.trim(),
//                                 'prenom': prenomController.text.trim(),
//                                 'matricule': matriculeController.text.trim(),
//                                 'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                                 'email': emailController.text.trim(),
//                               };
//                               try {
//                                 await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                                 Navigator.pop(context);
//                                 _loadData();
//                               } catch (e) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                                 );
//                               }
//                             },
//                             child: Text('Enregistrer', style: GoogleFonts.poppins(color: AppColors.accentColor, fontSize: 12)),
//                           ),
//                         ],
//                       );
//                     },
//                   );
//                 },
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//               ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//               : 'Non spécifiée'),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.accentColor, size: 20),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               '$label:',
//               style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
//             ),
//           ),
//           Text(
//             value,
//             style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textColor),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: isActive ? AppColors.successColor.withOpacity(0.1) : AppColors.errorColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(16),
//         gradient: LinearGradient(
//           colors: isActive ? [AppColors.successColor.withOpacity(0.05), AppColors.lightBackgroundColor] : [AppColors.errorColor.withOpacity(0.05), AppColors.lightBackgroundColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             isActive ? Icons.check_circle : Icons.cancel,
//             color: isActive ? AppColors.successColor : AppColors.errorColor,
//             size: 28,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: isActive ? AppColors.successColor : AppColors.errorColor),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     if (_subscriptionHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(16),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     final validHistory = _subscriptionHistory.where((entry) {
//       return entry['mois'] != null && entry['subscriptionType'] != null && entry['startDate'] != null && entry['endDate'] != null && entry['group'] != null;
//     }).toList();

//     if (validHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(16),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription valide',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     validHistory.sort((a, b) {
//       final dateA = a['endDate'] is Timestamp
//           ? (a['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(a['endDate'].toString());
//       final dateB = b['endDate'] is Timestamp
//           ? (b['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(b['endDate'].toString());
//       return dateB?.compareTo(dateA ?? DateTime.now()) ?? 0;
//     });

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(16),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Historique des Subscriptions',
//             style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//           ),
//           const SizedBox(height: 8),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: validHistory.length,
//             itemBuilder: (context, index) {
//               final entry = validHistory[index];
//               final startDate = entry['startDate'] is Timestamp
//                   ? (entry['startDate'] as Timestamp).toDate().toLocal()
//                   : DateTime.tryParse(entry['startDate'].toString())?.toLocal();
//               final endDate = entry['endDate'] is Timestamp
//                   ? (entry['endDate'] as Timestamp).toDate().toLocal()
//                   : DateTime.tryParse(entry['endDate'].toString())?.toLocal();
//               final groupId = entry['group'] as String?;
//               final groupName = _getGroupNameFromId(groupId);

//               if (startDate == null || endDate == null) return const SizedBox.shrink();

//               return Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0),
//                 child: Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: AppColors.lightBackgroundColor,
//                     borderRadius: BorderRadius.circular(16),
//                     gradient: AppColors.secondaryGradient,
//                     boxShadow: [
//                       BoxShadow(
//                         color: AppColors.shadowColor.withOpacity(0.2),
//                         blurRadius: 8,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         '${entry['mois'] ?? 'Inconnu'} - ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                         style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textColor),
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         'Du ${DateFormat('dd/MM/yyyy').format(startDate)} au ${DateFormat('dd/MM/yyyy').format(endDate)}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         groupName ?? 'Non spécifié',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   String? _getGroupNameFromId(String? groupId) {
//     if (groupId == null) {
//       print('Group ID is null');
//       return null;
//     }
//     final group = _groups.firstWhere(
//       (g) => g['id'] == groupId,
//       orElse: () {
//         print('Aucun groupe trouvé pour ID: $groupId, groupes disponibles: $_groups');
//         return {'nom': null};
//       },
//     );
//     return group['nom'] as String?;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         backgroundColor: AppColors.primaryColor,
//         elevation: 0,
//         centerTitle: true,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildInfoSection(),
//                   const SizedBox(height: 20),
//                   _buildSubscriptionStatusSection(),
//                   const SizedBox(height: 20),
//                   _buildSubscriptionHistorySection(),
//                 ],
//               ),
//             ),
//     );
//   }
// }












///////////////////////new 1
///
///
///
///
///
///
///




// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       final groups = await dbService.getAllGroupes() ?? [];
//       print('Groupes chargés: $groups');
//       print('Subscriptions chargées: $subscriptions');
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _groups = groups;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString());
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString());
//     return endDate != null && endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Widget _buildInfoSection() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(16),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Informations Personnelles',
//                 style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//               ),
//               Row(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, color: AppColors.accentColor),
//                     onPressed: _isLoading ? null : () async {
//                       final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//                       final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//                       final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//                       final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//                       final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//                       await showDialog(
//                         context: context,
//                         builder: (context) {
//                           return AlertDialog(
//                             title: Text('Modifier les informations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textColor)),
//                             content: SingleChildScrollView(
//                               child: Column(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   TextField(
//                                     controller: nomController,
//                                     decoration: InputDecoration(labelText: 'Nom *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                   ),
//                                   TextField(
//                                     controller: prenomController,
//                                     decoration: InputDecoration(labelText: 'Prénom *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                   ),
//                                   TextField(
//                                     controller: matriculeController,
//                                     decoration: InputDecoration(labelText: 'Matricule', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                     enabled: false,
//                                   ),
//                                   TextField(
//                                     controller: telephoneController,
//                                     decoration: InputDecoration(labelText: 'Téléphone', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                     keyboardType: TextInputType.phone,
//                                   ),
//                                   TextField(
//                                     controller: emailController,
//                                     decoration: InputDecoration(labelText: 'Email *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                     keyboardType: TextInputType.emailAddress,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             actions: [
//                               TextButton(
//                                 onPressed: () => Navigator.pop(context),
//                                 child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12)),
//                               ),
//                               TextButton(
//                                 onPressed: () async {
//                                   if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                                     ScaffoldMessenger.of(context).showSnackBar(
//                                       SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires', style: GoogleFonts.poppins(fontSize: 12))),
//                                     );
//                                     return;
//                                   }
//                                   final updatedAdherent = {
//                                     'nom': nomController.text.trim(),
//                                     'prenom': prenomController.text.trim(),
//                                     'matricule': matriculeController.text.trim(),
//                                     'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                                     'email': emailController.text.trim(),
//                                   };
//                                   try {
//                                     await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                                     Navigator.pop(context);
//                                     _loadData();
//                                   } catch (e) {
//                                     ScaffoldMessenger.of(context).showSnackBar(
//                                       SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                                     );
//                                   }
//                                 },
//                                 child: Text('Enregistrer', style: GoogleFonts.poppins(color: AppColors.accentColor, fontSize: 12)),
//                               ),
//                             ],
//                           );
//                         },
//                       );
//                     },
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.add, color: AppColors.accentColor),
//                     onPressed: _isLoading
//                         ? null
//                         : () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                               ),
//                             );
//                           },
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//               ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//               : 'Non spécifiée'),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.accentColor, size: 20),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               '$label:',
//               style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
//             ),
//           ),
//           Text(
//             value,
//             style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textColor),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: isActive ? AppColors.successColor.withOpacity(0.1) : AppColors.errorColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(16),
//         gradient: LinearGradient(
//           colors: isActive ? [AppColors.successColor.withOpacity(0.05), AppColors.lightBackgroundColor] : [AppColors.errorColor.withOpacity(0.05), AppColors.lightBackgroundColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             isActive ? Icons.check_circle : Icons.cancel,
//             color: isActive ? AppColors.successColor : AppColors.errorColor,
//             size: 28,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: isActive ? AppColors.successColor : AppColors.errorColor),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     if (_subscriptionHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(16),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     final validHistory = _subscriptionHistory.where((entry) {
//       return entry['mois'] != null && entry['subscriptionType'] != null && entry['startDate'] != null && entry['endDate'] != null && entry['group'] != null;
//     }).toList();

//     if (validHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(16),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription valide',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     validHistory.sort((a, b) {
//       final dateA = a['endDate'] is Timestamp
//           ? (a['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(a['endDate'].toString());
//       final dateB = b['endDate'] is Timestamp
//           ? (b['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(b['endDate'].toString());
//       return dateB?.compareTo(dateA ?? DateTime.now()) ?? 0;
//     });

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(16),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Historique des Subscriptions',
//             style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//           ),
//           const SizedBox(height: 8),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: validHistory.length,
//             itemBuilder: (context, index) {
//               final entry = validHistory[index];
//               final startDate = entry['startDate'] is Timestamp
//                   ? (entry['startDate'] as Timestamp).toDate().toLocal()
//                   : DateTime.tryParse(entry['startDate'].toString())?.toLocal();
//               final endDate = entry['endDate'] is Timestamp
//                   ? (entry['endDate'] as Timestamp).toDate().toLocal()
//                   : DateTime.tryParse(entry['endDate'].toString())?.toLocal();
//               final groupId = entry['group'] as String?;
//               final groupName = _getGroupNameFromId(groupId);

//               if (startDate == null || endDate == null) return const SizedBox.shrink();

//               return Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0),
//                 child: Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: AppColors.lightBackgroundColor,
//                     borderRadius: BorderRadius.circular(16),
//                     gradient: AppColors.secondaryGradient,
//                     boxShadow: [
//                       BoxShadow(
//                         color: AppColors.shadowColor.withOpacity(0.2),
//                         blurRadius: 8,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         '${entry['mois'] ?? 'Inconnu'} - ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                         style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textColor),
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         'Du ${DateFormat('dd/MM/yyyy').format(startDate)} au ${DateFormat('dd/MM/yyyy').format(endDate)}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         groupName ?? 'Non spécifié',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   String? _getGroupNameFromId(String? groupId) {
//     if (groupId == null) {
//       print('Group ID is null');
//       return null;
//     }
//     final group = _groups.firstWhere(
//       (g) => g['id'] == groupId,
//       orElse: () {
//         print('Aucun groupe trouvé pour ID: $groupId, groupes disponibles: $_groups');
//         return {'nom': null};
//       },
//     );
//     return group['nom'] as String?;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         backgroundColor: AppColors.primaryColor,
//         elevation: 0,
//         centerTitle: true,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildInfoSection(),
//                   const SizedBox(height: 20),
//                   _buildSubscriptionStatusSection(),
//                   const SizedBox(height: 20),
//                   _buildSubscriptionHistorySection(),
//                 ],
//               ),
//             ),
//     );
//   }
// }










//////////////// avec choix multip
///
///
///
///

// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       final groups = await dbService.getAllGroupes() ?? [];
//       print('Groupes chargés: $groups');
//       print('Subscriptions chargées: $subscriptions');
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _groups = groups;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString());
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString());
//     return endDate != null && endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Widget _buildInfoSection() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(16),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Informations Personnelles',
//                 style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//               ),
//               Row(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, color: AppColors.accentColor),
//                     onPressed: _isLoading ? null : () async {
//                       final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//                       final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//                       final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//                       final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//                       final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//                       await showDialog(
//                         context: context,
//                         builder: (context) {
//                           return AlertDialog(
//                             title: Text('Modifier les informations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 14, color: AppColors.textColor)),
//                             content: SingleChildScrollView(
//                               child: Column(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: [
//                                   TextField(
//                                     controller: nomController,
//                                     decoration: InputDecoration(labelText: 'Nom *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                   ),
//                                   TextField(
//                                     controller: prenomController,
//                                     decoration: InputDecoration(labelText: 'Prénom *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                   ),
//                                   TextField(
//                                     controller: matriculeController,
//                                     decoration: InputDecoration(labelText: 'Matricule', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                     enabled: false,
//                                   ),
//                                   TextField(
//                                     controller: telephoneController,
//                                     decoration: InputDecoration(labelText: 'Téléphone', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                     keyboardType: TextInputType.phone,
//                                   ),
//                                   TextField(
//                                     controller: emailController,
//                                     decoration: InputDecoration(labelText: 'Email *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                                     keyboardType: TextInputType.emailAddress,
//                                   ),
//                                 ],
//                               ),
//                             ),
//                             actions: [
//                               TextButton(
//                                 onPressed: () => Navigator.pop(context),
//                                 child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12)),
//                               ),
//                               TextButton(
//                                 onPressed: () async {
//                                   if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                                     ScaffoldMessenger.of(context).showSnackBar(
//                                       SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires', style: GoogleFonts.poppins(fontSize: 12))),
//                                     );
//                                     return;
//                                   }
//                                   final updatedAdherent = {
//                                     'nom': nomController.text.trim(),
//                                     'prenom': prenomController.text.trim(),
//                                     'matricule': matriculeController.text.trim(),
//                                     'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                                     'email': emailController.text.trim(),
//                                   };
//                                   try {
//                                     await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                                     Navigator.pop(context);
//                                     _loadData();
//                                   } catch (e) {
//                                     ScaffoldMessenger.of(context).showSnackBar(
//                                       SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                                     );
//                                   }
//                                 },
//                                 child: Text('Enregistrer', style: GoogleFonts.poppins(color: AppColors.accentColor, fontSize: 12)),
//                               ),
//                             ],
//                           );
//                         },
//                       );
//                     },
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.add, color: AppColors.accentColor),
//                     onPressed: _isLoading
//                         ? null
//                         : () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                               ),
//                             );
//                           },
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//               ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//               : 'Non spécifiée'),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.accentColor, size: 20),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               '$label:',
//               style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
//             ),
//           ),
//           Text(
//             value,
//             style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textColor),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: isActive ? AppColors.successColor.withOpacity(0.1) : AppColors.errorColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(16),
//         gradient: LinearGradient(
//           colors: isActive ? [AppColors.successColor.withOpacity(0.05), AppColors.lightBackgroundColor] : [AppColors.errorColor.withOpacity(0.05), AppColors.lightBackgroundColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             isActive ? Icons.check_circle : Icons.cancel,
//             color: isActive ? AppColors.successColor : AppColors.errorColor,
//             size: 28,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: isActive ? AppColors.successColor : AppColors.errorColor),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     if (_subscriptionHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(16),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     // Filtrer et trier les abonnements directement depuis _subscriptionHistory
//     final validHistory = _subscriptionHistory.where((entry) {
//       return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
//     }).toList();

//     if (validHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(16),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription valide',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     validHistory.sort((a, b) {
//       final dateA = (a['endDate'] is Timestamp)
//           ? (a['endDate'] as Timestamp).toDate()
//           : DateTime.parse(a['endDate'].toString());
//       final dateB = (b['endDate'] is Timestamp)
//           ? (b['endDate'] as Timestamp).toDate()
//           : DateTime.parse(b['endDate'].toString());
//       return dateB.compareTo(dateA);
//     });

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(16),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Historique des Subscriptions',
//             style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//           ),
//           const SizedBox(height: 8),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: validHistory.length,
//             itemBuilder: (context, index) {
//               final entry = validHistory[index];
//               final startDate = (entry['startDate'] is Timestamp)
//                   ? (entry['startDate'] as Timestamp).toDate()
//                   : DateTime.parse(entry['startDate'].toString());
//               final endDate = (entry['endDate'] is Timestamp)
//                   ? (entry['endDate'] as Timestamp).toDate()
//                   : DateTime.parse(entry['endDate'].toString());
//               final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
//               final groupNames = _getGroupNamesFromIds(groupIds);

//               return Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0),
//                 child: Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: AppColors.lightBackgroundColor,
//                     borderRadius: BorderRadius.circular(16),
//                     gradient: AppColors.secondaryGradient,
//                     boxShadow: [
//                       BoxShadow(
//                         color: AppColors.shadowColor.withOpacity(0.2),
//                         blurRadius: 8,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Type: ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                         style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textColor),
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         'Du ${DateFormat('dd/MM/yyyy').format(startDate.toLocal())} au ${DateFormat('dd/MM/yyyy').format(endDate.toLocal())}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         'Groupes:',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       if (groupNames.isEmpty)
//                         Text(
//                           'Non spécifié',
//                           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         )
//                       else
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: groupNames.map((groupName) => Padding(
//                             padding: const EdgeInsets.only(left: 8.0),
//                             child: Text(
//                               groupName,
//                               style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                             ),
//                           )).toList(),
//                         ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   List<String> _getGroupNamesFromIds(List<String> groupIds) {
//     return groupIds.map((groupId) {
//       if (groupId == null || groupId.isEmpty) return 'Inconnu';
//       final group = _groups.firstWhere(
//         (g) => g['id'] == groupId,
//         orElse: () => {'nom': 'Non trouvé'},
//       );
//       return group['nom'] as String? ?? 'Non trouvé';
//     }).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         backgroundColor: AppColors.primaryColor,
//         elevation: 0,
//         centerTitle: true,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//           : SingleChildScrollView(
//               padding: const EdgeInsets.all(16.0),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildInfoSection(),
//                   const SizedBox(height: 20),
//                   _buildSubscriptionStatusSection(),
//                   const SizedBox(height: 20),
//                   _buildSubscriptionHistorySection(),
//                 ],
//               ),
//             ),
//     );
//   }
// }




// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//     _loadGroups();
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? [];
//       if (mounted) {
//         setState(() {
//           _groups = groups;
//         });
//       }
//     } catch (e) {
//       print('Erreur lors du chargement des groupes: $e');
//     }
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//     return endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

// Future<void> _editSubscription(Map<String, dynamic> subscription) async {
//   print('Édition de l\'abonnement: $subscription'); // Journal pour débogage
//   final subscriptionId = subscription['id'] as String?;
//   if (subscriptionId == null) {
//     print('Erreur: subscriptionId est null');
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Erreur: ID de l\'abonnement manquant')),
//     );
//     return;
//   }

//   DateTime? startDate;
//   try {
//     startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//   } catch (e) {
//     print('Erreur lors de la conversion de startDate: $e');
//     startDate = DateTime.now();
//   }

//   DateTime? endDate;
//   try {
//     endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//   } catch (e) {
//     print('Erreur lors de la conversion de endDate: $e');
//     endDate = DateTime.now();
//   }

//   String? subscriptionType = subscription['subscriptionType']?.toString() ?? 'Starter 1 mois';
//   List<String> initialGroupIds = List<String>.from(subscription['groupIds']?.cast<String>() ?? []);

//   final List<String> subscriptionTypes = [
//     'Starter 1 mois',
//     'Silver 3 mois',
//     'Gold 6 mois',
//     'Diamond 1 an',
//   ];

//   await showDialog(
//     context: context,
//     builder: (context) {
//       List<String> selectedGroupIds = List.from(initialGroupIds); // Copie des IDs initiaux
//       return StatefulBuilder(
//         builder: (context, setStateDialog) {
//           return AlertDialog(
//             title: Text('Modifier l\'abonnement', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
//             content: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   TextField(
//                     readOnly: true,
//                     decoration: InputDecoration(
//                       labelText: 'Date de début *',
//                       suffixIcon: IconButton(
//                         icon: Icon(Icons.calendar_today, color: AppColors.accentColor),
//                         onPressed: () async {
//                           final picked = await showDatePicker(
//                             context: context,
//                             initialDate: startDate ?? DateTime.now(),
//                             firstDate: DateTime(2025),
//                             lastDate: DateTime(2030),
//                           );
//                           if (picked != null) {
//                             setStateDialog(() {
//                               startDate = picked;
//                               endDate = _calculateEndDate(picked, subscriptionType);
//                             });
//                           }
//                         },
//                       ),
//                     ),
//                     controller: TextEditingController(
//                         text: startDate != null ? DateFormat('dd/MM/yyyy').format(startDate!) : ''),
//                   ),
//                   const SizedBox(height: 16),
//                   TextField(
//                     readOnly: true,
//                     decoration: InputDecoration(
//                       labelText: 'Date de fin *',
//                       suffixIcon: IconButton(
//                         icon: Icon(Icons.calendar_today, color: AppColors.accentColor),
//                         onPressed: () async {
//                           final picked = await showDatePicker(
//                             context: context,
//                             initialDate: endDate ?? DateTime.now(),
//                             firstDate: DateTime(2025),
//                             lastDate: DateTime(2030),
//                           );
//                           if (picked != null) {
//                             setStateDialog(() {
//                               endDate = picked;
//                             });
//                           }
//                         },
//                       ),
//                     ),
//                     controller: TextEditingController(
//                         text: endDate != null ? DateFormat('dd/MM/yyyy').format(endDate!) : ''),
//                   ),
//                   const SizedBox(height: 16),
//                   DropdownButtonFormField<String>(
//                     value: subscriptionTypes.contains(subscriptionType) ? subscriptionType : subscriptionTypes[0],
//                     decoration: const InputDecoration(labelText: 'Type d\'abonnement *'),
//                     items: subscriptionTypes.map((type) {
//                       return DropdownMenuItem<String>(
//                         value: type,
//                         child: Text(type),
//                       );
//                     }).toList(),
//                     onChanged: (value) {
//                       setStateDialog(() {
//                         subscriptionType = value;
//                         if (startDate != null) {
//                           endDate = _calculateEndDate(startDate, value);
//                         }
//                       });
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   ElevatedButton(
//                     onPressed: () async {
//                       await showDialog(
//                         context: context,
//                         builder: (context) {
//                           return AlertDialog(
//                             title: Text('Sélectionner les groupes', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
//                             content: SingleChildScrollView(
//                               child: Column(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: _groups.map((group) {
//                                   final groupId = group['id'] as String?;
//                                   if (groupId == null) return const SizedBox.shrink();
//                                   return CheckboxListTile(
//                                     title: Text(group['nom'] ?? 'Groupe sans nom', style: GoogleFonts.poppins()),
//                                     value: selectedGroupIds.contains(groupId),
//                                     onChanged: (bool? value) {
//                                       setStateDialog(() {
//                                         if (value == true) {
//                                           if (!selectedGroupIds.contains(groupId)) {
//                                             selectedGroupIds.add(groupId);
//                                           }
//                                         } else {
//                                           selectedGroupIds.remove(groupId);
//                                         }
//                                       });
//                                     },
//                                     controlAffinity: ListTileControlAffinity.leading,
//                                     activeColor: AppColors.accentColor,
//                                   );
//                                 }).toList(),
//                               ),
//                             ),
//                             actions: [
//                               TextButton(
//                                 onPressed: () => Navigator.pop(context),
//                                 child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor)),
//                               ),
//                               TextButton(
//                                 onPressed: () => Navigator.pop(context),
//                                 child: Text('Valider', style: GoogleFonts.poppins(color: AppColors.accentColor)),
//                               ),
//                             ],
//                           );
//                         },
//                       );
//                     },
//                     child: Text('Sélectionner les groupes', style: GoogleFonts.poppins()),
//                   ),
//                 ],
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor)),
//               ),
//               TextButton(
//                 onPressed: () async {
//                   if (startDate == null || endDate == null || subscriptionType == null || selectedGroupIds.isEmpty) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text('Veuillez remplir tous les champs')),
//                     );
//                     return;
//                   }
//                   final updatedSubscription = {
//                     'startDate': Timestamp.fromDate(startDate!),
//                     'endDate': Timestamp.fromDate(endDate!),
//                     'subscriptionType': subscriptionType,
//                     'groupIds': selectedGroupIds,
//                     'mois': DateFormat('MMMM', 'fr_FR').format(startDate!),
//                   };
//                   try {
//                     print('Mise à jour de l\'abonnement: $updatedSubscription');
//                     await DbService().updateSubscription(widget.adherentId, subscriptionId, updatedSubscription);
//                     Navigator.pop(context);
//                     _loadData();
//                   } catch (e) {
//                     print('Erreur lors de la mise à jour: $e');
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text('Erreur lors de la mise à jour: $e')),
//                     );
//                   }
//                 },
//                 child: Text('Enregistrer', style: GoogleFonts.poppins(color: AppColors.accentColor)),
//               ),
//             ],
//           );
//         },
//       );
//     },
//   );
// }
//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null) return null;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 1 an': 12,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _navigateToEditAdherent() async {
//     final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//     final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//     final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//     final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//     final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text('Modifier les informations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: nomController,
//                   decoration: InputDecoration(labelText: 'Nom *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                 ),
//                 TextField(
//                   controller: prenomController,
//                   decoration: InputDecoration(labelText: 'Prénom *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                 ),
//                 TextField(
//                   controller: matriculeController,
//                   decoration: InputDecoration(labelText: 'Matricule', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                   enabled: false,
//                 ),
//                 TextField(
//                   controller: telephoneController,
//                   decoration: InputDecoration(labelText: 'Téléphone', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                   keyboardType: TextInputType.phone,
//                 ),
//                 TextField(
//                   controller: emailController,
//                   decoration: InputDecoration(labelText: 'Email *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                   keyboardType: TextInputType.emailAddress,
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor)),
//             ),
//             TextButton(
//               onPressed: () async {
//                 if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires')),
//                   );
//                   return;
//                 }
//                 final updatedAdherent = {
//                   'nom': nomController.text.trim(),
//                   'prenom': prenomController.text.trim(),
//                   'matricule': matriculeController.text.trim(),
//                   'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                   'email': emailController.text.trim(),
//                 };
//                 try {
//                   await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                   Navigator.pop(context);
//                   _loadData();
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Erreur lors de la mise à jour: $e')),
//                   );
//                 }
//               },
//               child: Text('Enregistrer', style: GoogleFonts.poppins(color: AppColors.accentColor)),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildInfoSection() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(16),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Informations Personnelles',
//                 style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//               ),
//               Row(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, color: AppColors.accentColor),
//                     onPressed: _isLoading ? null : _navigateToEditAdherent,
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.add, color: AppColors.accentColor),
//                     onPressed: _isLoading
//                         ? null
//                         : () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                               ),
//                             ).then((_) => _loadData());
//                           },
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//               ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//               : 'Non spécifiée'),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.accentColor, size: 20),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               '$label:',
//               style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
//             ),
//           ),
//           Text(
//             value,
//             style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textColor),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: isActive ? AppColors.successColor.withOpacity(0.1) : AppColors.errorColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(16),
//         gradient: LinearGradient(
//           colors: isActive ? [AppColors.successColor.withOpacity(0.05), AppColors.lightBackgroundColor] : [AppColors.errorColor.withOpacity(0.05), AppColors.lightBackgroundColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             isActive ? Icons.check_circle : Icons.cancel,
//             color: isActive ? AppColors.successColor : AppColors.errorColor,
//             size: 28,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: isActive ? AppColors.successColor : AppColors.errorColor),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     if (_subscriptionHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(16),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     final validHistory = _subscriptionHistory.where((entry) {
//       return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
//     }).toList();

//     if (validHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(16),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 8,
//               offset: const Offset(0, 4),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription valide',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     validHistory.sort((a, b) {
//       final dateA = (a['endDate'] is Timestamp)
//           ? (a['endDate'] as Timestamp).toDate()
//           : DateTime.parse(a['endDate'].toString());
//       final dateB = (b['endDate'] is Timestamp)
//           ? (b['endDate'] as Timestamp).toDate()
//           : DateTime.parse(b['endDate'].toString());
//       return dateB.compareTo(dateA);
//     });

//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(16),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Historique des Subscriptions',
//             style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//           ),
//           const SizedBox(height: 8),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: validHistory.length,
//             itemBuilder: (context, index) {
//               final entry = validHistory[index];
//               final startDate = (entry['startDate'] is Timestamp)
//                   ? (entry['startDate'] as Timestamp).toDate()
//                   : DateTime.tryParse(entry['startDate'].toString()) ?? DateTime.now();
//               final endDate = (entry['endDate'] is Timestamp)
//                   ? (entry['endDate'] as Timestamp).toDate()
//                   : DateTime.tryParse(entry['endDate'].toString()) ?? DateTime.now();
//               final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
//               final groupNames = _getGroupNamesFromIds(groupIds);

//               return Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 8.0),
//                 child: Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: AppColors.lightBackgroundColor,
//                     borderRadius: BorderRadius.circular(16),
//                     gradient: AppColors.secondaryGradient,
//                     boxShadow: [
//                       BoxShadow(
//                         color: AppColors.shadowColor.withOpacity(0.2),
//                         blurRadius: 8,
//                         offset: const Offset(0, 4),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Expanded(
//                             child: Text(
//                               'Type: ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                               style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textColor),
//                             ),
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                             onPressed: () => _editSubscription(entry),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         'Du ${DateFormat('dd/MM/yyyy').format(startDate.toLocal())} au ${DateFormat('dd/MM/yyyy').format(endDate.toLocal())}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         'Groupes:',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       if (groupNames.isEmpty)
//                         Text(
//                           'Non spécifié',
//                           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         )
//                       else
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: groupNames.map((groupName) => Padding(
//                             padding: const EdgeInsets.only(left: 8.0),
//                             child: Text(
//                               groupName,
//                               style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                             ),
//                           )).toList(),
//                         ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   List<String> _getGroupNamesFromIds(List<String> groupIds) {
//     return groupIds.map((groupId) {
//       final group = _groups.firstWhere(
//         (g) => g['id'] == groupId,
//         orElse: () => {'nom': 'Non trouvé'},
//       );
//       return group['nom'] as String? ?? 'Non trouvé';
//     }).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         elevation: 0,
//         backgroundColor: Colors.transparent,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//           : RefreshIndicator(
//               onRefresh: _loadData,
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildInfoSection(),
//                     const SizedBox(height: 20),
//                     _buildSubscriptionStatusSection(),
//                     const SizedBox(height: 20),
//                     _buildSubscriptionHistorySection(),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }


















// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//     _loadGroups();
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? [];
//       if (mounted) {
//         setState(() {
//           _groups = groups;
//         });
//       }
//     } catch (e) {
//       print('Erreur lors du chargement des groupes: $e');
//     }
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//     return endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

// Future<void> _editSubscription(Map<String, dynamic> subscription) async {
//   print('Édition de l\'abonnement: $subscription'); // Journal pour débogage
//   final subscriptionId = subscription['id'] as String?;
//   if (subscriptionId == null) {
//     print('Erreur: subscriptionId est null');
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(content: Text('Erreur: ID de l\'abonnement manquant')),
//     );
//     return;
//   }

//   DateTime? startDate;
//   try {
//     startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//   } catch (e) {
//     print('Erreur lors de la conversion de startDate: $e');
//     startDate = DateTime.now();
//   }

//   DateTime? endDate;
//   try {
//     endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//   } catch (e) {
//     print('Erreur lors de la conversion de endDate: $e');
//     endDate = DateTime.now();
//   }

//   String? subscriptionType = subscription['subscriptionType']?.toString() ?? 'Starter 1 mois';
//   List<String> initialGroupIds = List<String>.from(subscription['groupIds']?.cast<String>() ?? []);

//   final List<String> subscriptionTypes = [
//     'Starter 1 mois',
//     'Silver 3 mois',
//     'Gold 6 mois',
//     'Diamond 1 an',
//   ];

//   await showDialog(
//     context: context,
//     builder: (context) {
//       List<String> selectedGroupIds = List.from(initialGroupIds); // Copie des IDs initiaux
//       return StatefulBuilder(
//         builder: (context, setStateDialog) {
//           return AlertDialog(
//             title: Text('Modifier l\'abonnement', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
//             content: SingleChildScrollView(
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   TextField(
//                     readOnly: true,
//                     decoration: InputDecoration(
//                       labelText: 'Date de début *',
//                       suffixIcon: IconButton(
//                         icon: Icon(Icons.calendar_today, color: AppColors.accentColor),
//                         onPressed: () async {
//                           final picked = await showDatePicker(
//                             context: context,
//                             initialDate: startDate ?? DateTime.now(),
//                             firstDate: DateTime(2025),
//                             lastDate: DateTime(2030),
//                           );
//                           if (picked != null) {
//                             setStateDialog(() {
//                               startDate = picked;
//                               endDate = _calculateEndDate(picked, subscriptionType);
//                             });
//                           }
//                         },
//                       ),
//                     ),
//                     controller: TextEditingController(
//                         text: startDate != null ? DateFormat('dd/MM/yyyy').format(startDate!) : ''),
//                   ),
//                   const SizedBox(height: 16),
//                   TextField(
//                     readOnly: true,
//                     decoration: InputDecoration(
//                       labelText: 'Date de fin *',
//                       suffixIcon: IconButton(
//                         icon: Icon(Icons.calendar_today, color: AppColors.accentColor),
//                         onPressed: () async {
//                           final picked = await showDatePicker(
//                             context: context,
//                             initialDate: endDate ?? DateTime.now(),
//                             firstDate: DateTime(2025),
//                             lastDate: DateTime(2030),
//                           );
//                           if (picked != null) {
//                             setStateDialog(() {
//                               endDate = picked;
//                             });
//                           }
//                         },
//                       ),
//                     ),
//                     controller: TextEditingController(
//                         text: endDate != null ? DateFormat('dd/MM/yyyy').format(endDate!) : ''),
//                   ),
//                   const SizedBox(height: 16),
//                   DropdownButtonFormField<String>(
//                     value: subscriptionTypes.contains(subscriptionType) ? subscriptionType : subscriptionTypes[0],
//                     decoration: const InputDecoration(labelText: 'Type d\'abonnement *'),
//                     items: subscriptionTypes.map((type) {
//                       return DropdownMenuItem<String>(
//                         value: type,
//                         child: Text(type),
//                       );
//                     }).toList(),
//                     onChanged: (value) {
//                       setStateDialog(() {
//                         subscriptionType = value;
//                         if (startDate != null) {
//                           endDate = _calculateEndDate(startDate, value);
//                         }
//                       });
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   ElevatedButton(
//                     onPressed: () async {
//                       await showDialog(
//                         context: context,
//                         builder: (context) {
//                           return AlertDialog(
//                             title: Text('Sélectionner les groupes', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
//                             content: SingleChildScrollView(
//                               child: Column(
//                                 mainAxisSize: MainAxisSize.min,
//                                 children: _groups.map((group) {
//                                   final groupId = group['id'] as String?;
//                                   if (groupId == null) return const SizedBox.shrink();
//                                   return CheckboxListTile(
//                                     title: Text(group['nom'] ?? 'Groupe sans nom', style: GoogleFonts.poppins()),
//                                     value: selectedGroupIds.contains(groupId),
//                                     onChanged: (bool? value) {
//                                       setStateDialog(() {
//                                         if (value == true) {
//                                           if (!selectedGroupIds.contains(groupId)) {
//                                             selectedGroupIds.add(groupId);
//                                           }
//                                         } else {
//                                           selectedGroupIds.remove(groupId);
//                                         }
//                                       });
//                                     },
//                                     controlAffinity: ListTileControlAffinity.leading,
//                                     activeColor: AppColors.accentColor,
//                                   );
//                                 }).toList(),
//                               ),
//                             ),
//                             actions: [
//                               TextButton(
//                                 onPressed: () => Navigator.pop(context),
//                                 child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor)),
//                               ),
//                               TextButton(
//                                 onPressed: () => Navigator.pop(context),
//                                 child: Text('Valider', style: GoogleFonts.poppins(color: AppColors.accentColor)),
//                               ),
//                             ],
//                           );
//                         },
//                       );
//                     },
//                     child: Text('Sélectionner les groupes', style: GoogleFonts.poppins()),
//                   ),
//                 ],
//               ),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context),
//                 child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor)),
//               ),
//               TextButton(
//                 onPressed: () async {
//                   if (startDate == null || endDate == null || subscriptionType == null || selectedGroupIds.isEmpty) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text('Veuillez remplir tous les champs')),
//                     );
//                     return;
//                   }
//                   final updatedSubscription = {
//                     'startDate': Timestamp.fromDate(startDate!),
//                     'endDate': Timestamp.fromDate(endDate!),
//                     'subscriptionType': subscriptionType,
//                     'groupIds': selectedGroupIds,
//                     'mois': DateFormat('MMMM', 'fr_FR').format(startDate!),
//                   };
//                   try {
//                     print('Mise à jour de l\'abonnement: $updatedSubscription');
//                     await DbService().updateSubscription(widget.adherentId, subscriptionId, updatedSubscription);
//                     Navigator.pop(context);
//                     _loadData();
//                   } catch (e) {
//                     print('Erreur lors de la mise à jour: $e');
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text('Erreur lors de la mise à jour: $e')),
//                     );
//                   }
//                 },
//                 child: Text('Enregistrer', style: GoogleFonts.poppins(color: AppColors.accentColor)),
//               ),
//             ],
//           );
//         },
//       );
//     },
//   );
// }
//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null) return null;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 1 an': 12,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _navigateToEditAdherent() async {
//     final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//     final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//     final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//     final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//     final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text('Modifier les informations', style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: nomController,
//                   decoration: InputDecoration(labelText: 'Nom *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                 ),
//                 TextField(
//                   controller: prenomController,
//                   decoration: InputDecoration(labelText: 'Prénom *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                 ),
//                 TextField(
//                   controller: matriculeController,
//                   decoration: InputDecoration(labelText: 'Matricule', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                   enabled: false,
//                 ),
//                 TextField(
//                   controller: telephoneController,
//                   decoration: InputDecoration(labelText: 'Téléphone', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                   keyboardType: TextInputType.phone,
//                 ),
//                 TextField(
//                   controller: emailController,
//                   decoration: InputDecoration(labelText: 'Email *', labelStyle: TextStyle(color: AppColors.secondaryTextColor)),
//                   keyboardType: TextInputType.emailAddress,
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.secondaryTextColor)),
//             ),
//             TextButton(
//               onPressed: () async {
//                 if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires')),
//                   );
//                   return;
//                 }
//                 final updatedAdherent = {
//                   'nom': nomController.text.trim(),
//                   'prenom': prenomController.text.trim(),
//                   'matricule': matriculeController.text.trim(),
//                   'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                   'email': emailController.text.trim(),
//                 };
//                 try {
//                   await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                   Navigator.pop(context);
//                   _loadData();
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Erreur lors de la mise à jour: $e')),
//                   );
//                 }
//               },
//               child: Text('Enregistrer', style: GoogleFonts.poppins(color: AppColors.accentColor)),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Widget _buildInfoSection() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(16),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Informations Personnelles',
//                 style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//               ),
//               Row(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, color: AppColors.accentColor),
//                     onPressed: _isLoading ? null : _navigateToEditAdherent,
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.add, color: AppColors.accentColor),
//                     onPressed: _isLoading
//                         ? null
//                         : () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                               ),
//                             ).then((_) => _loadData());
//                           },
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//               ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//               : 'Non spécifiée'),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.accentColor, size: 20),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               '$label:',
//               style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
//             ),
//           ),
//           Text(
//             value,
//             style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textColor),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: isActive ? AppColors.successColor.withOpacity(0.1) : AppColors.errorColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(16),
//         gradient: LinearGradient(
//           colors: isActive ? [AppColors.successColor.withOpacity(0.05), AppColors.lightBackgroundColor] : [AppColors.errorColor.withOpacity(0.05), AppColors.lightBackgroundColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             isActive ? Icons.check_circle : Icons.cancel,
//             color: isActive ? AppColors.successColor : AppColors.errorColor,
//             size: 28,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: isActive ? AppColors.successColor : AppColors.errorColor),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

// Widget _buildSubscriptionHistorySection() {
//   if (_subscriptionHistory.isEmpty) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(16),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Text(
//         'Aucun historique de subscription',
//         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//       ),
//     );
//   }

//   final validHistory = _subscriptionHistory.where((entry) {
//     return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
//   }).toList();

//   if (validHistory.isEmpty) {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(16),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 8,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Text(
//         'Aucun historique de subscription valide',
//         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//       ),
//     );
//   }

//   validHistory.sort((a, b) {
//     final dateA = (a['endDate'] is Timestamp)
//         ? (a['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(a['endDate'].toString()) ?? DateTime.now();
//     final dateB = (b['endDate'] is Timestamp)
//         ? (b['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(b['endDate'].toString()) ?? DateTime.now();
//     return dateB.compareTo(dateA);
//   });

//   return Container(
//     padding: const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       color: AppColors.lightBackgroundColor,
//       borderRadius: BorderRadius.circular(16),
//       gradient: AppColors.secondaryGradient,
//       boxShadow: [
//         BoxShadow(
//           color: AppColors.shadowColor.withOpacity(0.2),
//           blurRadius: 8,
//           offset: const Offset(0, 4),
//         ),
//       ],
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Historique des Subscriptions',
//           style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//         ),
//         const SizedBox(height: 8),
//         ListView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: validHistory.length,
//           itemBuilder: (context, index) {
//             final entry = validHistory[index];
//             final startDate = (entry['startDate'] is Timestamp)
//                 ? (entry['startDate'] as Timestamp).toDate()
//                 : DateTime.tryParse(entry['startDate'].toString()) ?? DateTime.now();
//             final endDate = (entry['endDate'] is Timestamp)
//                 ? (entry['endDate'] as Timestamp).toDate()
//                 : DateTime.tryParse(entry['endDate'].toString()) ?? DateTime.now();
//             final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
//             final groupNames = _getGroupNamesFromIds(groupIds);

//             return Padding(
//               padding: const EdgeInsets.symmetric(vertical: 8.0),
//               child: Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   color: AppColors.lightBackgroundColor,
//                   borderRadius: BorderRadius.circular(16),
//                   gradient: AppColors.secondaryGradient,
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColors.textColor.withOpacity(0.2),
//                       blurRadius: 8,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Expanded(
//                           child: Text(
//                             'Type: ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                             style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w500, color: AppColors.textColor),
//                           ),
//                         ),
//                         IconButton(
//                           icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                           onPressed: () {
//                             print('Bouton Modifier cliqué pour entry: $entry'); // Débogage
//                             _editSubscription(entry); // Appel direct
//                           },
//                           splashRadius: 20, // Ajustement pour une meilleure interactivité
//                           tooltip: 'Modifier l\'abonnement',
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       'Du ${DateFormat('dd/MM/yyyy').format(startDate.toLocal())} au ${DateFormat('dd/MM/yyyy').format(endDate.toLocal())}',
//                       style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       'Groupes:',
//                       style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     ),
//                     if (groupNames.isEmpty)
//                       Text(
//                         'Non spécifié',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       )
//                     else
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: groupNames.map((groupName) => Padding(
//                               padding: const EdgeInsets.only(left: 8.0),
//                               child: Text(
//                                 groupName,
//                                 style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                               ),
//                             )).toList(),
//                       ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ],
//     ),
//   );
// }

//   List<String> _getGroupNamesFromIds(List<String> groupIds) {
//     return groupIds.map((groupId) {
//       final group = _groups.firstWhere(
//         (g) => g['id'] == groupId,
//         orElse: () => {'nom': 'Non trouvé'},
//       );
//       return group['nom'] as String? ?? 'Non trouvé';
//     }).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         elevation: 0,
//         backgroundColor: Colors.transparent,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//           : RefreshIndicator(
//               onRefresh: _loadData,
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: const EdgeInsets.all(16.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildInfoSection(),
//                     const SizedBox(height: 20),
//                     _buildSubscriptionStatusSection(),
//                     const SizedBox(height: 20),
//                     _buildSubscriptionHistorySection(),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }







// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:multi_select_flutter/multi_select_flutter.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [
//     {'id': 'couche', 'nom': 'Couché'},
//     {'id': 'decouche', 'nom': 'Découché'},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//     _loadGroups();
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? _groups;
//       if (mounted) {
//         setState(() {
//           _groups = groups.isNotEmpty ? groups : _groups;
//         });
//       }
//     } catch (e) {
//       print('Erreur lors du chargement des groupes: $e');
//     }
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//     return endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Future<void> _editSubscription(Map<String, dynamic> subscription) async {
//     print('Édition de l\'abonnement: $subscription');
//     final subscriptionId = subscription['id'] as String?;
//     if (subscriptionId == null) {
//       print('Erreur: subscriptionId est null');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Erreur: ID de l\'abonnement manquant', style: GoogleFonts.poppins(fontSize: 12))),
//       );
//       return;
//     }

//     DateTime? startDate;
//     try {
//       startDate = subscription['startDate'] is Timestamp
//           ? (subscription['startDate'] as Timestamp).toDate()
//           : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//     } catch (e) {
//       print('Erreur lors de la conversion de startDate: $e');
//       startDate = DateTime.now();
//     }

//     DateTime? endDate;
//     try {
//       endDate = subscription['endDate'] is Timestamp
//           ? (subscription['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//     } catch (e) {
//       print('Erreur lors de la conversion de endDate: $e');
//       endDate = DateTime.now();
//     }

//     String? subscriptionType = subscription['subscriptionType']?.toString() ?? 'Starter 1 mois';
//     Set<String> selectedGroupIds = List<String>.from(subscription['groupIds']?.cast<String>() ?? []).toSet();

//     final List<String> subscriptionTypes = [
//       'Starter 1 mois',
//       'Silver 3 mois',
//       'Gold 6 mois',
//       'Diamond 1 an',
//     ];

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setStateDialog) {
//             return AlertDialog(
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//               backgroundColor: AppColors.lightBackgroundColor,
//               title: Text(
//                 'Modifier l\'abonnement',
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.textColor,
//                 ),
//               ),
//               content: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     TextField(
//                       readOnly: true,
//                       decoration: InputDecoration(
//                         labelText: 'Date de début *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                         suffixIcon: IconButton(
//                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 20),
//                           onPressed: () async {
//                             final picked = await showDatePicker(
//                               context: context,
//                               initialDate: startDate ?? DateTime.now(),
//                               firstDate: DateTime(2025),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) {
//                                 return Theme(
//                                   data: ThemeData.light().copyWith(
//                                     colorScheme: ColorScheme.light(
//                                       primary: AppColors.accentColor,
//                                       onPrimary: AppColors.white,
//                                       surface: AppColors.lightBackgroundColor,
//                                     ),
//                                     dialogBackgroundColor: AppColors.lightBackgroundColor,
//                                   ),
//                                   child: child!,
//                                 );
//                               },
//                             );
//                             if (picked != null) {
//                               setStateDialog(() {
//                                 startDate = picked;
//                                 endDate = _calculateEndDate(picked, subscriptionType);
//                               });
//                             }
//                           },
//                         ),
//                       ),
//                       controller: TextEditingController(
//                           text: startDate != null ? DateFormat('dd/MM/yyyy').format(startDate!) : ''),
//                       style: GoogleFonts.poppins(fontSize: 12),
//                     ),
//                     const SizedBox(height: 12),
//                     TextField(
//                       readOnly: true,
//                       decoration: InputDecoration(
//                         labelText: 'Date de fin *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                         suffixIcon: IconButton(
//                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 20),
//                           onPressed: () async {
//                             final picked = await showDatePicker(
//                               context: context,
//                               initialDate: endDate ?? DateTime.now(),
//                               firstDate: DateTime(2025),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) {
//                                 return Theme(
//                                   data: ThemeData.light().copyWith(
//                                     colorScheme: ColorScheme.light(
//                                       primary: AppColors.accentColor,
//                                       onPrimary: AppColors.white,
//                                       surface: AppColors.lightBackgroundColor,
//                                     ),
//                                     dialogBackgroundColor: AppColors.lightBackgroundColor,
//                                   ),
//                                   child: child!,
//                                 );
//                               },
//                             );
//                             if (picked != null) {
//                               setStateDialog(() {
//                                 endDate = picked;
//                               });
//                             }
//                           },
//                         ),
//                       ),
//                       controller: TextEditingController(
//                           text: endDate != null ? DateFormat('dd/MM/yyyy').format(endDate!) : ''),
//                       style: GoogleFonts.poppins(fontSize: 12),
//                     ),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<String>(
//                       value: subscriptionTypes.contains(subscriptionType) ? subscriptionType : subscriptionTypes[0],
//                       decoration: InputDecoration(
//                         labelText: 'Type d\'abonnement *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                       ),
//                       items: subscriptionTypes.map((type) {
//                         return DropdownMenuItem<String>(
//                           value: type,
//                           child: Text(type, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor)),
//                         );
//                       }).toList(),
//                       onChanged: (value) {
//                         setStateDialog(() {
//                           subscriptionType = value;
//                           if (startDate != null) {
//                             endDate = _calculateEndDate(startDate, value);
//                           }
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Sélectionnez les groupes:',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                         color: AppColors.textColor,
//                       ),
//                     ),
//                     MultiSelectDialogField<String>(
//                       items: _groups
//                           .map((g) => MultiSelectItem<String>(g['id'] as String, g['nom'] as String))
//                           .toList(),
//                       initialValue: selectedGroupIds.toList(),
//                       title: Text('Groupes', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor)),
//                       buttonText: Text(
//                         'Sélectionnez les groupes',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: AppColors.accentColor),
//                         color: Colors.transparent,
//                       ),
//                       chipDisplay: MultiSelectChipDisplay(
//                         textStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor),
//                         chipColor: AppColors.accentColor.withOpacity(0.2),
//                       ),
//                       onConfirm: (values) {
//                         setStateDialog(() {
//                           print('Selected groups: $values');
//                           selectedGroupIds = values.toSet();
//                           print('Updated selectedGroupIds: $selectedGroupIds');
//                         });
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text(
//                     'Annuler',
//                     style: GoogleFonts.poppins(
//                       fontSize: 12,
//                       color: AppColors.secondaryTextColor,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   style: TextButton.styleFrom(
//                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     minimumSize: Size(80, 36),
//                   ),
//                 ),
//                 ElevatedButton(
//                   onPressed: () async {
//                     if (startDate == null || endDate == null || subscriptionType == null || selectedGroupIds.isEmpty) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('Veuillez remplir tous les champs', style: GoogleFonts.poppins(fontSize: 12))),
//                       );
//                       return;
//                     }
//                     final updatedSubscription = {
//                       'startDate': Timestamp.fromDate(startDate!),
//                       'endDate': Timestamp.fromDate(endDate!),
//                       'subscriptionType': subscriptionType,
//                       'groupIds': selectedGroupIds.toList(),
//                       'mois': DateFormat('MMMM', 'fr_FR').format(startDate!),
//                     };
//                     try {
//                       print('Mise à jour de l\'abonnement: $updatedSubscription');
//                       await DbService().updateSubscription(widget.adherentId, subscriptionId, updatedSubscription);
//                       Navigator.pop(context);
//                       _loadData();
//                     } catch (e) {
//                       print('Erreur lors de la mise à jour: $e');
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                       );
//                     }
//                   },
//                   child: Text(
//                     'Enregistrer',
//                     style: GoogleFonts.poppins(
//                       fontSize: 12,
//                       color: AppColors.white,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.accentColor,
//                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     minimumSize: Size(80, 36),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     elevation: 2,
//                   ),
//                 ),
//               ],
//               actionsPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             );
//           },
//         );
//       },
//     );
//   }

//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null) return null;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 1 an': 12,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _navigateToEditAdherent() async {
//     final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//     final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//     final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//     final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//     final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           backgroundColor: AppColors.lightBackgroundColor,
//           title: Text(
//             'Modifier les informations',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textColor,
//             ),
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: nomController,
//                   decoration: InputDecoration(
//                     labelText: 'Nom *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: prenomController,
//                   decoration: InputDecoration(
//                     labelText: 'Prénom *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: matriculeController,
//                   decoration: InputDecoration(
//                     labelText: 'Matricule',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   enabled: false,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: telephoneController,
//                   decoration: InputDecoration(
//                     labelText: 'Téléphone',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   keyboardType: TextInputType.phone,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: emailController,
//                   decoration: InputDecoration(
//                     labelText: 'Email *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   keyboardType: TextInputType.emailAddress,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text(
//                 'Annuler',
//                 style: GoogleFonts.poppins(
//                   fontSize: 12,
//                   color: AppColors.secondaryTextColor,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               style: TextButton.styleFrom(
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 minimumSize: Size(80, 36),
//               ),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires', style: GoogleFonts.poppins(fontSize: 12))),
//                   );
//                   return;
//                 }
//                 final updatedAdherent = {
//                   'nom': nomController.text.trim(),
//                   'prenom': prenomController.text.trim(),
//                   'matricule': matriculeController.text.trim(),
//                   'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                   'email': emailController.text.trim(),
//                 };
//                 try {
//                   await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                   Navigator.pop(context);
//                   _loadData();
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                   );
//                 }
//               },
//               child: Text(
//                 'Enregistrer',
//                 style: GoogleFonts.poppins(
//                   fontSize: 12,
//                   color: AppColors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentColor,
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 minimumSize: Size(80, 36),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 elevation: 2,
//               ),
//             ),
//           ],
//           actionsPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         );
//       },
//     );
//   }

//   Widget _buildInfoSection() {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(12),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Informations Personnelles',
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.textColor,
//                 ),
//               ),
//               Row(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                     onPressed: _isLoading ? null : _navigateToEditAdherent,
//                     tooltip: 'Modifier le profil',
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.add, color: AppColors.accentColor, size: 20),
//                     onPressed: _isLoading
//                         ? null
//                         : () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                               ),
//                             ).then((_) => _loadData());
//                           },
//                     tooltip: 'Ajouter un abonnement',
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//               ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//               : 'Non spécifiée'),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.accentColor, size: 18),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               '$label:',
//               style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//             ),
//           ),
//           Text(
//             value,
//             style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textColor),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: isActive ? AppColors.successColor.withOpacity(0.1) : AppColors.errorColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         gradient: LinearGradient(
//           colors: isActive
//               ? [AppColors.successColor.withOpacity(0.05), AppColors.lightBackgroundColor]
//               : [AppColors.errorColor.withOpacity(0.05), AppColors.lightBackgroundColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             isActive ? Icons.check_circle : Icons.cancel,
//             color: isActive ? AppColors.successColor : AppColors.errorColor,
//             size: 24,
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: isActive ? AppColors.successColor : AppColors.errorColor,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     if (_subscriptionHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(12),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 6,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     final validHistory = _subscriptionHistory.where((entry) {
//       return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
//     }).toList();

//     if (validHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(12),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 6,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription valide',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     validHistory.sort((a, b) {
//       final dateA = (a['endDate'] is Timestamp)
//           ? (a['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(a['endDate'].toString()) ?? DateTime.now();
//       final dateB = (b['endDate'] is Timestamp)
//           ? (b['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(b['endDate'].toString()) ?? DateTime.now();
//       return dateB.compareTo(dateA);
//     });

//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(12),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Historique des Subscriptions',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textColor,
//             ),
//           ),
//           const SizedBox(height: 10),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: validHistory.length,
//             itemBuilder: (context, index) {
//               final entry = validHistory[index];
//               final startDate = (entry['startDate'] is Timestamp)
//                   ? (entry['startDate'] as Timestamp).toDate()
//                   : DateTime.tryParse(entry['startDate'].toString()) ?? DateTime.now();
//               final endDate = (entry['endDate'] is Timestamp)
//                   ? (entry['endDate'] as Timestamp).toDate()
//                   : DateTime.tryParse(entry['endDate'].toString()) ?? DateTime.now();
//               final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
//               final groupNames = _getGroupNamesFromIds(groupIds);

//               return Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 6.0),
//                 child: Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: AppColors.white.withOpacity(0.95),
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: [
//                       BoxShadow(
//                         color: AppColors.shadowColor.withOpacity(0.15),
//                         blurRadius: 4,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Expanded(
//                             child: Text(
//                               'Type: ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                               style: GoogleFonts.poppins(
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.w600,
//                                 color: AppColors.textColor,
//                               ),
//                             ),
//                           ),
//                           IconButton(
//                             icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                             onPressed: () {
//                               print('Bouton Modifier cliqué pour entry: $entry');
//                               _editSubscription(entry);
//                             },
//                             splashRadius: 20,
//                             tooltip: 'Modifier l\'abonnement',
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         'Du ${DateFormat('dd/MM/yyyy').format(startDate.toLocal())} au ${DateFormat('dd/MM/yyyy').format(endDate.toLocal())}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         'Groupes:',
//                         style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.secondaryTextColor),
//                       ),
//                       if (groupNames.isEmpty)
//                         Text(
//                           'Non spécifié',
//                           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         )
//                       else
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: groupNames.map((groupName) => Padding(
//                                 padding: const EdgeInsets.only(left: 8.0, top: 2),
//                                 child: Text(
//                                   '• $groupName',
//                                   style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                                 ),
//                               )).toList(),
//                         ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   List<String> _getGroupNamesFromIds(List<String> groupIds) {
//     return groupIds.map((groupId) {
//       final group = _groups.firstWhere(
//         (g) => g['id'] == groupId,
//         orElse: () => {'nom': 'Non trouvé'},
//       );
//       return group['nom'] as String? ?? 'Non trouvé';
//     }).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(
//             color: AppColors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//           ),
//         ),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: AppColors.primaryGradient,
//           ),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white, size: 20),
//           onPressed: () => Navigator.pop(context),
//         ),
//         elevation: 0,
//         backgroundColor: Colors.transparent,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//           : RefreshIndicator(
//               onRefresh: _loadData,
//               color: AppColors.accentColor,
//               backgroundColor: AppColors.lightBackgroundColor,
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: const EdgeInsets.all(12.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildInfoSection(),
//                     const SizedBox(height: 16),
//                     _buildSubscriptionStatusSection(),
//                     const SizedBox(height: 16),
//                     _buildSubscriptionHistorySection(),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }







// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:multi_select_flutter/multi_select_flutter.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [
//     {'id': 'couche', 'nom': 'Couché'},
//     {'id': 'decouche', 'nom': 'Découché'},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//     _loadGroups();
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? _groups;
//       if (mounted) {
//         setState(() {
//           _groups = groups.isNotEmpty ? groups : _groups;
//         });
//       }
//     } catch (e) {
//       print('Erreur lors du chargement des groupes: $e');
//     }
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//     return endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Future<void> _editSubscription(Map<String, dynamic> subscription) async {
//     print('Édition de l\'abonnement: $subscription');
//     final subscriptionId = subscription['id'] as String?;
//     if (subscriptionId == null) {
//       print('Erreur: subscriptionId est null');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Erreur: ID de l\'abonnement manquant', style: GoogleFonts.poppins(fontSize: 12))),
//       );
//       return;
//     }

//     DateTime? startDate;
//     try {
//       startDate = subscription['startDate'] is Timestamp
//           ? (subscription['startDate'] as Timestamp).toDate()
//           : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//     } catch (e) {
//       print('Erreur lors de la conversion de startDate: $e');
//       startDate = DateTime.now();
//     }

//     DateTime? endDate;
//     try {
//       endDate = subscription['endDate'] is Timestamp
//           ? (subscription['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//     } catch (e) {
//       print('Erreur lors de la conversion de endDate: $e');
//       endDate = DateTime.now();
//     }

//     String? subscriptionType = subscription['subscriptionType']?.toString() ?? 'Starter 1 mois';
//     Set<String> selectedGroupIds = List<String>.from(subscription['groupIds']?.cast<String>() ?? []).toSet();

//     final List<String> subscriptionTypes = [
//       'Starter 1 mois',
//       'Silver 3 mois',
//       'Gold 6 mois',
//       'Diamond 1 an',
//     ];

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setStateDialog) {
//             return AlertDialog(
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//               backgroundColor: AppColors.lightBackgroundColor,
//               title: Text(
//                 'Modifier l\'abonnement',
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.textColor,
//                 ),
//               ),
//               content: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     TextField(
//                       readOnly: true,
//                       decoration: InputDecoration(
//                         labelText: 'Date de début *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                         suffixIcon: IconButton(
//                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 20),
//                           onPressed: () async {
//                             final picked = await showDatePicker(
//                               context: context,
//                               initialDate: startDate ?? DateTime.now(),
//                               firstDate: DateTime(2025),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) {
//                                 return Theme(
//                                   data: ThemeData.light().copyWith(
//                                     colorScheme: ColorScheme.light(
//                                       primary: AppColors.accentColor,
//                                       onPrimary: AppColors.white,
//                                       surface: AppColors.lightBackgroundColor,
//                                     ),
//                                     dialogBackgroundColor: AppColors.lightBackgroundColor,
//                                   ),
//                                   child: child!,
//                                 );
//                               },
//                             );
//                             if (picked != null) {
//                               setStateDialog(() {
//                                 startDate = picked;
//                                 endDate = _calculateEndDate(picked, subscriptionType);
//                               });
//                             }
//                           },
//                         ),
//                       ),
//                       controller: TextEditingController(
//                           text: startDate != null ? DateFormat('dd/MM/yyyy').format(startDate!) : ''),
//                       style: GoogleFonts.poppins(fontSize: 12),
//                     ),
//                     const SizedBox(height: 12),
//                     TextField(
//                       readOnly: true,
//                       decoration: InputDecoration(
//                         labelText: 'Date de fin *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                         suffixIcon: IconButton(
//                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 20),
//                           onPressed: () async {
//                             final picked = await showDatePicker(
//                               context: context,
//                               initialDate: endDate ?? DateTime.now(),
//                               firstDate: DateTime(2025),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) {
//                                 return Theme(
//                                   data: ThemeData.light().copyWith(
//                                     colorScheme: ColorScheme.light(
//                                       primary: AppColors.accentColor,
//                                       onPrimary: AppColors.white,
//                                       surface: AppColors.lightBackgroundColor,
//                                     ),
//                                     dialogBackgroundColor: AppColors.lightBackgroundColor,
//                                   ),
//                                   child: child!,
//                                 );
//                               },
//                             );
//                             if (picked != null) {
//                               setStateDialog(() {
//                                 endDate = picked;
//                               });
//                             }
//                           },
//                         ),
//                       ),
//                       controller: TextEditingController(
//                           text: endDate != null ? DateFormat('dd/MM/yyyy').format(endDate!) : ''),
//                       style: GoogleFonts.poppins(fontSize: 12),
//                     ),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<String>(
//                       value: subscriptionTypes.contains(subscriptionType) ? subscriptionType : subscriptionTypes[0],
//                       decoration: InputDecoration(
//                         labelText: 'Type d\'abonnement *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                       ),
//                       items: subscriptionTypes.map((type) {
//                         return DropdownMenuItem<String>(
//                           value: type,
//                           child: Text(type, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor)),
//                         );
//                       }).toList(),
//                       onChanged: (value) {
//                         setStateDialog(() {
//                           subscriptionType = value;
//                           if (startDate != null) {
//                             endDate = _calculateEndDate(startDate, value);
//                           }
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Sélectionnez les groupes:',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                         color: AppColors.textColor,
//                       ),
//                     ),
//                     MultiSelectDialogField<String>(
//                       items: _groups
//                           .map((g) => MultiSelectItem<String>(g['id'] as String, g['nom'] as String))
//                           .toList(),
//                       initialValue: selectedGroupIds.toList(),
//                       title: Text('Groupes', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor)),
//                       buttonText: Text(
//                         'Sélectionnez les groupes',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: AppColors.accentColor),
//                         color: Colors.transparent,
//                       ),
//                       chipDisplay: MultiSelectChipDisplay(
//                         textStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor),
//                         chipColor: AppColors.accentColor.withOpacity(0.2),
//                       ),
//                       onConfirm: (values) {
//                         setStateDialog(() {
//                           print('Selected groups: $values');
//                           selectedGroupIds = values.toSet();
//                           print('Updated selectedGroupIds: $selectedGroupIds');
//                         });
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text(
//                     'Annuler',
//                     style: GoogleFonts.poppins(
//                       fontSize: 12,
//                       color: AppColors.secondaryTextColor,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   style: TextButton.styleFrom(
//                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     minimumSize: Size(80, 36),
//                   ),
//                 ),
//                 ElevatedButton(
//                   onPressed: () async {
//                     if (startDate == null || endDate == null || subscriptionType == null || selectedGroupIds.isEmpty) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('Veuillez remplir tous les champs', style: GoogleFonts.poppins(fontSize: 12))),
//                       );
//                       return;
//                     }
//                     final updatedSubscription = {
//                       'startDate': Timestamp.fromDate(startDate!),
//                       'endDate': Timestamp.fromDate(endDate!),
//                       'subscriptionType': subscriptionType,
//                       'groupIds': selectedGroupIds.toList(),
//                       'mois': DateFormat('MMMM', 'fr_FR').format(startDate!),
//                     };
//                     try {
//                       print('Mise à jour de l\'abonnement: $updatedSubscription');
//                       await DbService().updateSubscription(widget.adherentId, subscriptionId, updatedSubscription);
//                       Navigator.pop(context);
//                       _loadData();
//                     } catch (e) {
//                       print('Erreur lors de la mise à jour: $e');
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                       );
//                     }
//                   },
//                   child: Text(
//                     'Enregistrer',
//                     style: GoogleFonts.poppins(
//                       fontSize: 12,
//                       color: AppColors.white,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.accentColor,
//                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     minimumSize: Size(80, 36),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     elevation: 2,
//                   ),
//                 ),
//               ],
//               actionsPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             );
//           },
//         );
//       },
//     );
//   }

//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null) return null;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 1 an': 12,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _navigateToEditAdherent() async {
//     final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//     final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//     final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//     final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//     final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           backgroundColor: AppColors.lightBackgroundColor,
//           title: Text(
//             'Modifier les informations',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textColor,
//             ),
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: nomController,
//                   decoration: InputDecoration(
//                     labelText: 'Nom *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: prenomController,
//                   decoration: InputDecoration(
//                     labelText: 'Prénom *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: matriculeController,
//                   decoration: InputDecoration(
//                     labelText: 'Matricule',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   enabled: false,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: telephoneController,
//                   decoration: InputDecoration(
//                     labelText: 'Téléphone',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   keyboardType: TextInputType.phone,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: emailController,
//                   decoration: InputDecoration(
//                     labelText: 'Email *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   keyboardType: TextInputType.emailAddress,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text(
//                 'Annuler',
//                 style: GoogleFonts.poppins(
//                   fontSize: 12,
//                   color: AppColors.secondaryTextColor,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               style: TextButton.styleFrom(
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 minimumSize: Size(80, 36),
//               ),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires', style: GoogleFonts.poppins(fontSize: 12))),
//                   );
//                   return;
//                 }
//                 final updatedAdherent = {
//                   'nom': nomController.text.trim(),
//                   'prenom': prenomController.text.trim(),
//                   'matricule': matriculeController.text.trim(),
//                   'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                   'email': emailController.text.trim(),
//                 };
//                 try {
//                   await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                   Navigator.pop(context);
//                   _loadData();
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                   );
//                 }
//               },
//               child: Text(
//                 'Enregistrer',
//                 style: GoogleFonts.poppins(
//                   fontSize: 12,
//                   color: AppColors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentColor,
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 minimumSize: Size(80, 36),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 elevation: 2,
//               ),
//             ),
//           ],
//           actionsPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         );
//       },
//     );
//   }

//   Widget _buildInfoSection() {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(12),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Informations Personnelles',
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.textColor,
//                 ),
//               ),
//               Row(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                     onPressed: _isLoading ? null : _navigateToEditAdherent,
//                     tooltip: 'Modifier le profil',
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.add, color: AppColors.accentColor, size: 20),
//                     onPressed: _isLoading
//                         ? null
//                         : () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                               ),
//                             ).then((_) => _loadData());
//                           },
//                     tooltip: 'Ajouter un abonnement',
//                   ),

//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//               ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//               : 'Non spécifiée'),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.accentColor, size: 18),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               '$label:',
//               style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//             ),
//           ),
//           Text(
//             value,
//             style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textColor),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: isActive ? AppColors.successColor.withOpacity(0.1) : AppColors.errorColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         gradient: LinearGradient(
//           colors: isActive
//               ? [AppColors.successColor.withOpacity(0.05), AppColors.lightBackgroundColor]
//               : [AppColors.errorColor.withOpacity(0.05), AppColors.lightBackgroundColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             isActive ? Icons.check_circle : Icons.cancel,
//             color: isActive ? AppColors.successColor : AppColors.errorColor,
//             size: 24,
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: isActive ? AppColors.successColor : AppColors.errorColor,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     if (_subscriptionHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(12),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 6,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     final validHistory = _subscriptionHistory.where((entry) {
//       return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
//     }).toList();

//     if (validHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(12),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 6,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription valide',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     validHistory.sort((a, b) {
//       final dateA = (a['endDate'] is Timestamp)
//           ? (a['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(a['endDate'].toString()) ?? DateTime.now();
//       final dateB = (b['endDate'] is Timestamp)
//           ? (b['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(b['endDate'].toString()) ?? DateTime.now();
//       return dateB.compareTo(dateA);
//     });

//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(12),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Historique des Subscriptions',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textColor,
//             ),
//           ),
//           const SizedBox(height: 10),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: validHistory.length,
//             itemBuilder: (context, index) {
//               final entry = validHistory[index];
//               final startDate = (entry['startDate'] is Timestamp)
//                   ? (entry['startDate'] as Timestamp).toDate()
//                   : DateTime.tryParse(entry['startDate'].toString()) ?? DateTime.now();
//               final endDate = (entry['endDate'] is Timestamp)
//                   ? (entry['endDate'] as Timestamp).toDate()
//                   : DateTime.tryParse(entry['endDate'].toString()) ?? DateTime.now();
//               final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
//               final groupNames = _getGroupNamesFromIds(groupIds);

//               return Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 6.0),
//                 child: Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: AppColors.white.withOpacity(0.95),
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: [
//                       BoxShadow(
//                         color: AppColors.shadowColor.withOpacity(0.15),
//                         blurRadius: 4,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Expanded(
//                             child: Text(
//                               'Type: ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                               style: GoogleFonts.poppins(
//                                 fontSize: 12,
//                                 fontWeight: FontWeight.w600,
//                                 color: AppColors.textColor,
//                               ),
//                             ),
//                           ),
//                           Row(
//                             children: [
//                               IconButton(
//                                 icon: const Icon(Icons.track_changes, color: AppColors.accentColor, size: 20),
//                                 onPressed: () {
//                                   ScaffoldMessenger.of(context).showSnackBar(
//                                     const SnackBar(
//                                       content: Text('Fonctionnalité objectif non implémentée'),
//                                       duration: Duration(seconds: 2),
//                                     ),
//                                   );
//                                 },
//                                 splashRadius: 20,
//                                 tooltip: 'Définir un objectif',
//                               ),
//                               IconButton(
//                                 icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                                 onPressed: () {
//                                   print('Bouton Modifier cliqué pour entry: $entry');
//                                   _editSubscription(entry);
//                                 },
//                                 splashRadius: 20,
//                                 tooltip: 'Modifier l\'abonnement',
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         'Du ${DateFormat('dd/MM/yyyy').format(startDate.toLocal())} au ${DateFormat('dd/MM/yyyy').format(endDate.toLocal())}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         'Groupes:',
//                         style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.secondaryTextColor),
//                       ),
//                       if (groupNames.isEmpty)
//                         Text(
//                           'Non spécifié',
//                           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         )
//                       else
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: groupNames.map((groupName) => Padding(
//                                 padding: const EdgeInsets.only(left: 8.0, top: 2),
//                                 child: Text(
//                                   '• $groupName',
//                                   style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                                 ),
//                               )).toList(),
//                         ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   List<String> _getGroupNamesFromIds(List<String> groupIds) {
//     return groupIds.map((groupId) {
//       final group = _groups.firstWhere(
//         (g) => g['id'] == groupId,
//         orElse: () => {'nom': 'Non trouvé'},
//       );
//       return group['nom'] as String? ?? 'Non trouvé';
//     }).toList();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(
//             color: AppColors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//           ),
//         ),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: AppColors.primaryGradient,
//           ),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white, size: 20),
//           onPressed: () => Navigator.pop(context),
//         ),
//         elevation: 0,
//         backgroundColor: Colors.transparent,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//           : RefreshIndicator(
//               onRefresh: _loadData,
//               color: AppColors.accentColor,
//               backgroundColor: AppColors.lightBackgroundColor,
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: const EdgeInsets.all(12.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildInfoSection(),
//                     const SizedBox(height: 16),
//                     _buildSubscriptionStatusSection(),
//                     const SizedBox(height: 16),
//                     _buildSubscriptionHistorySection(),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }









/////////////////////////////// objectif
///
///
///
///


// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/Fiche_Technique_Page.dart';
// import 'package:aqa_app/Seances_Traking_Page.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:multi_select_flutter/multi_select_flutter.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//     _loadGroups();
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? [];
//       if (mounted) {
//         setState(() {
//           _groups = groups;
//         });
//       }
//     } catch (e) {
//       print('Erreur lors du chargement des groupes: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Erreur lors du chargement des groupes: $e', style: GoogleFonts.poppins(fontSize: 12))),
//         );
//       }
//     }
//   }

//   Future<void> _loadData() async {
//     try {
//       setState(() => _isLoading = true);
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//     return endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Future<void> _editSubscription(Map<String, dynamic> subscription) async {
//     print('Édition de l\'abonnement: $subscription');
//     final subscriptionId = subscription['id'] as String?;
//     if (subscriptionId == null) {
//       print('Erreur: subscriptionId est null');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Erreur: ID de l\'abonnement manquant', style: GoogleFonts.poppins(fontSize: 12))),
//       );
//       return;
//     }

//     DateTime? startDate;
//     try {
//       startDate = subscription['startDate'] is Timestamp
//           ? (subscription['startDate'] as Timestamp).toDate()
//           : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//     } catch (e) {
//       print('Erreur lors de la conversion de startDate: $e');
//       startDate = DateTime.now();
//     }

//     DateTime? endDate;
//     try {
//       endDate = subscription['endDate'] is Timestamp
//           ? (subscription['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//     } catch (e) {
//       print('Erreur lors de la conversion de endDate: $e');
//       endDate = DateTime.now();
//     }

//     String? subscriptionType = subscription['subscriptionType']?.toString() ?? 'Starter 1 mois';
//     List<String> selectedGroupIds = List<String>.from(subscription['groupIds']?.cast<String>() ?? []);

//     final List<String> subscriptionTypes = [
//       'Starter 1 mois',
//       'Silver 3 mois',
//       'Gold 6 mois',
//       'Diamond 1 an',
//     ];

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setStateDialog) {
//             return AlertDialog(
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//               backgroundColor: AppColors.lightBackgroundColor,
//               title: Text(
//                 'Modifier l\'abonnement',
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.textColor,
//                 ),
//               ),
//               content: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     TextField(
//                       readOnly: true,
//                       decoration: InputDecoration(
//                         labelText: 'Date de début *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                         suffixIcon: IconButton(
//                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 20),
//                           onPressed: () async {
//                             final picked = await showDatePicker(
//                               context: context,
//                               initialDate: startDate ?? DateTime.now(),
//                               firstDate: DateTime(2025),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) {
//                                 return Theme(
//                                   data: ThemeData.light().copyWith(
//                                     colorScheme: ColorScheme.light(
//                                       primary: AppColors.accentColor,
//                                       onPrimary: AppColors.white,
//                                       surface: AppColors.lightBackgroundColor,
//                                     ),
//                                     dialogBackgroundColor: AppColors.lightBackgroundColor,
//                                   ),
//                                   child: child!,
//                                 );
//                               },
//                             );
//                             if (picked != null) {
//                               setStateDialog(() {
//                                 startDate = picked;
//                                 endDate = _calculateEndDate(picked, subscriptionType);
//                               });
//                             }
//                           },
//                         ),
//                       ),
//                       controller: TextEditingController(
//                           text: startDate != null ? DateFormat('dd/MM/yyyy').format(startDate!) : ''),
//                       style: GoogleFonts.poppins(fontSize: 12),
//                     ),
//                     const SizedBox(height: 12),
//                     TextField(
//                       readOnly: true,
//                       decoration: InputDecoration(
//                         labelText: 'Date de fin *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                         suffixIcon: IconButton(
//                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 20),
//                           onPressed: () async {
//                             final picked = await showDatePicker(
//                               context: context,
//                               initialDate: endDate ?? DateTime.now(),
//                               firstDate: DateTime(2025),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) {
//                                 return Theme(
//                                   data: ThemeData.light().copyWith(
//                                     colorScheme: ColorScheme.light(
//                                       primary: AppColors.accentColor,
//                                       onPrimary: AppColors.white,
//                                       surface: AppColors.lightBackgroundColor,
//                                     ),
//                                     dialogBackgroundColor: AppColors.lightBackgroundColor,
//                                   ),
//                                   child: child!,
//                                 );
//                               },
//                             );
//                             if (picked != null) {
//                               setStateDialog(() {
//                                 endDate = picked;
//                               });
//                             }
//                           },
//                         ),
//                       ),
//                       controller: TextEditingController(
//                           text: endDate != null ? DateFormat('dd/MM/yyyy').format(endDate!) : ''),
//                       style: GoogleFonts.poppins(fontSize: 12),
//                     ),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<String>(
//                       value: subscriptionTypes.contains(subscriptionType) ? subscriptionType : subscriptionTypes[0],
//                       decoration: InputDecoration(
//                         labelText: 'Type d\'abonnement *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                       ),
//                       items: subscriptionTypes.map((type) {
//                         return DropdownMenuItem<String>(
//                           value: type,
//                           child: Text(type, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor)),
//                         );
//                       }).toList(),
//                       onChanged: (value) {
//                         setStateDialog(() {
//                           subscriptionType = value;
//                           if (startDate != null) {
//                             endDate = _calculateEndDate(startDate, value);
//                           }
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Sélectionnez les groupes:',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                         color: AppColors.textColor,
//                       ),
//                     ),
//                     MultiSelectDialogField<String>(
//                       items: _groups
//                           .map((g) => MultiSelectItem<String>(g['id'] as String, g['nom'] as String))
//                           .toList(),
//                       initialValue: selectedGroupIds,
//                       title: Text('Groupes', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor)),
//                       buttonText: Text(
//                         'Sélectionnez les groupes',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: AppColors.accentColor),
//                         color: Colors.transparent,
//                       ),
//                       chipDisplay: MultiSelectChipDisplay(
//                         textStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor),
//                         chipColor: AppColors.accentColor.withOpacity(0.2),
//                       ),
//                       onConfirm: (values) {
//                         setStateDialog(() {
//                           print('Selected groups: $values');
//                           selectedGroupIds = values;
//                           print('Updated selectedGroupIds: $selectedGroupIds');
//                         });
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text(
//                     'Annuler',
//                     style: GoogleFonts.poppins(
//                       fontSize: 12,
//                       color: AppColors.secondaryTextColor,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   style: TextButton.styleFrom(
//                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     minimumSize: Size(80, 36),
//                   ),
//                 ),
//                 ElevatedButton(
//                   onPressed: () async {
//                     if (startDate == null || endDate == null || subscriptionType == null || selectedGroupIds.isEmpty) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('Veuillez remplir tous les champs', style: GoogleFonts.poppins(fontSize: 12))),
//                       );
//                       return;
//                     }
//                     final updatedSubscription = {
//                       'startDate': Timestamp.fromDate(startDate!),
//                       'endDate': Timestamp.fromDate(endDate!),
//                       'subscriptionType': subscriptionType,
//                       'groupIds': selectedGroupIds,
//                       'mois': DateFormat('MMMM', 'fr_FR').format(startDate!),
//                     };
//                     try {
//                       print('Mise à jour de l\'abonnement: $updatedSubscription');
//                       await DbService().updateSubscription(widget.adherentId, subscriptionId, updatedSubscription);
//                       Navigator.pop(context);
//                       await _loadData();
//                     } catch (e) {
//                       print('Erreur lors de la mise à jour: $e');
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                       );
//                     }
//                   },
//                   child: Text(
//                     'Enregistrer',
//                     style: GoogleFonts.poppins(
//                       fontSize: 12,
//                       color: AppColors.white,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.accentColor,
//                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     minimumSize: Size(80, 36),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     elevation: 2,
//                   ),
//                 ),
//               ],
//               actionsPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             );
//           },
//         );
//       },
//     );
//   }

//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null) return null;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 1 an': 12,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _navigateToEditAdherent() async {
//     final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//     final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//     final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//     final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//     final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           backgroundColor: AppColors.lightBackgroundColor,
//           title: Text(
//             'Modifier les informations',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textColor,
//             ),
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: nomController,
//                   decoration: InputDecoration(
//                     labelText: 'Nom *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: prenomController,
//                   decoration: InputDecoration(
//                     labelText: 'Prénom *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: matriculeController,
//                   decoration: InputDecoration(
//                     labelText: 'Matricule',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   enabled: false,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: telephoneController,
//                   decoration: InputDecoration(
//                     labelText: 'Téléphone',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   keyboardType: TextInputType.phone,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: emailController,
//                   decoration: InputDecoration(
//                     labelText: 'Email *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   keyboardType: TextInputType.emailAddress,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text(
//                 'Annuler',
//                 style: GoogleFonts.poppins(
//                   fontSize: 12,
//                   color: AppColors.secondaryTextColor,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               style: TextButton.styleFrom(
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 minimumSize: Size(80, 36),
//               ),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires', style: GoogleFonts.poppins(fontSize: 12))),
//                   );
//                   return;
//                 }
//                 final updatedAdherent = {
//                   'nom': nomController.text.trim(),
//                   'prenom': prenomController.text.trim(),
//                   'matricule': matriculeController.text.trim(),
//                   'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                   'email': emailController.text.trim(),
//                 };
//                 try {
//                   await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                   Navigator.pop(context);
//                   await _loadData();
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                   );
//                 }
//               },
//               child: Text(
//                 'Enregistrer',
//                 style: GoogleFonts.poppins(
//                   fontSize: 12,
//                   color: AppColors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentColor,
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 minimumSize: Size(80, 36),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 elevation: 2,
//               ),
//             ),
//           ],
//           actionsPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         );
//       },
//     );
//   }

//   Widget _buildInfoSection() {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(12),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Informations Personnelles',
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.textColor,
//                 ),
//               ),
//               Row(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                     onPressed: _isLoading ? null : _navigateToEditAdherent,
//                     tooltip: 'Modifier le profil',
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.add, color: AppColors.accentColor, size: 20),
//                     onPressed: _isLoading
//                         ? null
//                         : () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                               ),
//                             ).then((_) => _loadData());
//                           },
//                     tooltip: 'Ajouter un abonnement',
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//               ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//               : 'Non spécifiée'),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.accentColor, size: 18),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               '$label:',
//               style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//             ),
//           ),
//           Text(
//             value,
//             style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textColor),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: isActive ? AppColors.successColor.withOpacity(0.1) : AppColors.errorColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         gradient: LinearGradient(
//           colors: isActive
//               ? [AppColors.successColor.withOpacity(0.05), AppColors.lightBackgroundColor]
//               : [AppColors.errorColor.withOpacity(0.05), AppColors.lightBackgroundColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             isActive ? Icons.check_circle : Icons.cancel,
//             color: isActive ? AppColors.successColor : AppColors.errorColor,
//             size: 24,
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: isActive ? AppColors.successColor : AppColors.errorColor,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   String _getGroupNamesFromIds(List<String> groupIds) {
//     return groupIds
//         .map((id) => _groups.firstWhere((g) => g['id'] == id, orElse: () => {'nom': 'Inconnu'})['nom'])
//         .join(', ');
//   }

//   Widget _buildSubscriptionHistorySection() {
//     if (_subscriptionHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(12),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 6,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     final validHistory = _subscriptionHistory.where((entry) {
//       return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
//     }).toList();

//     if (validHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(12),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 6,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: Text(
//           'Aucun historique de subscription valide',
//           style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//         ),
//       );
//     }

//     validHistory.sort((a, b) {
//       final dateA = (a['endDate'] is Timestamp)
//           ? (a['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(a['endDate'].toString()) ?? DateTime.now();
//       final dateB = (b['endDate'] is Timestamp)
//           ? (b['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(b['endDate'].toString()) ?? DateTime.now();
//       return dateB.compareTo(dateA);
//     });

//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(12),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Historique des Subscriptions',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textColor,
//             ),
//           ),
//           const SizedBox(height: 10),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: validHistory.length,
//             itemBuilder: (context, index) {
//               final entry = validHistory[index];
//               final startDate = (entry['startDate'] is Timestamp)
//                   ? (entry['startDate'] as Timestamp).toDate()
//                   : DateTime.tryParse(entry['startDate'].toString()) ?? DateTime.now();
//               final endDate = (entry['endDate'] is Timestamp)
//                   ? (entry['endDate'] as Timestamp).toDate()
//                   : DateTime.tryParse(entry['endDate'].toString()) ?? DateTime.now();
//               final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
//               final groupNames = _getGroupNamesFromIds(groupIds);

//               return Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 6.0),
//                 child: Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     borderRadius: BorderRadius.circular(10),
//                     color: Colors.white.withOpacity(0.9),
//                     boxShadow: [
//                       BoxShadow(
//                         color: AppColors.shadowColor.withOpacity(0.1),
//                         blurRadius: 4,
//                         offset: const Offset(0, 2),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Expanded(
//                             child: Text(
//                               entry['subscriptionType'] ?? 'Type inconnu',
//                               style: GoogleFonts.poppins(
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w600,
//                                 color: AppColors.textColor,
//                               ),
//                             ),
//                           ),
//                           Row(
//                             children: [
//                               IconButton(
//                                 icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                                 onPressed: () => _editSubscription(entry),
//                                 tooltip: 'Modifier l\'abonnement',
//                               ),
//                               IconButton(
//                                 icon: const Icon(Icons.description, color: AppColors.accentColor, size: 20),
//                                 onPressed: () {
//                                   Navigator.push(
//                                     context,
//                                     MaterialPageRoute(
//                                       builder: (context) => SeanceTrackingPage(
//                                         adherentId: widget.adherentId,
//                                         adherentData: _adherentData,
//                                         subscriptionId: entry['id'], subscriptionData: {},
//                                       ),
//                                     ),
//                                   ).then((_) => _loadData());
//                                 },
//                                 tooltip: 'Voir la fiche technique',
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         'Groupes: $groupNames',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       Text(
//                         'Début: ${DateFormat('dd/MM/yyyy').format(startDate)}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       Text(
//                         'Fin: ${DateFormat('dd/MM/yyyy').format(endDate)}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       Text(
//                         'Statut: ${_isSubscriptionActive(entry) ? 'Actif' : 'Expiré'}',
//                         style: GoogleFonts.poppins(
//                           fontSize: 12,
//                           color: _isSubscriptionActive(entry) ? AppColors.successColor : AppColors.errorColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(gradient: AppColors.primaryGradient),
//         ),
//         title: Text(
//           '${_adherentData['nom'] ?? 'Adhérent'} ${_adherentData['prenom'] ?? ''}',
//           style: GoogleFonts.poppins(
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//             color: AppColors.white,
//           ),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white, size: 20),
//           onPressed: () => Navigator.pop(context),
//         ),
//         elevation: 0,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//           : RefreshIndicator(
//               onRefresh: _loadData,
//               color: AppColors.accentColor,
//               backgroundColor: AppColors.lightBackgroundColor,
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.all(16),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildInfoSection(),
//                     const SizedBox(height: 16),
//                     _buildSubscriptionStatusSection(),
//                     const SizedBox(height: 16),
//                     _buildSubscriptionHistorySection(),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }




// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/Seances_Traking_Page.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:multi_select_flutter/multi_select_flutter.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [
//     {'id': 'couche', 'nom': 'Couché'},
//     {'id': 'decouche', 'nom': 'Découché'},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = widget.adherent;
//     _loadData();
//     _loadGroups();
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? _groups;
//       if (mounted) {
//         setState(() {
//           _groups = groups.isNotEmpty ? groups : _groups;
//         });
//       }
//     } catch (e) {
//       print('Erreur lors du chargement des groupes: $e');
//     }
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? widget.adherent;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur dans _loadData: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     if (subscription['startDate'] == null || subscription['endDate'] == null) return false;
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//     return endDate.isAfter(DateTime.now());
//   }

//   bool _hasActiveSubscription() {
//     if (_subscriptionHistory.isEmpty) return false;
//     return _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Future<void> _editSubscription(Map<String, dynamic> subscription) async {
//     print('Édition de l\'abonnement: $subscription');
//     final subscriptionId = subscription['id'] as String?;
//     if (subscriptionId == null) {
//       print('Erreur: subscriptionId est null');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Erreur: ID de l\'abonnement manquant', style: GoogleFonts.poppins(fontSize: 12))),
//       );
//       return;
//     }

//     DateTime? startDate;
//     try {
//       startDate = subscription['startDate'] is Timestamp
//           ? (subscription['startDate'] as Timestamp).toDate()
//           : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
//     } catch (e) {
//       print('Erreur lors de la conversion de startDate: $e');
//       startDate = DateTime.now();
//     }

//     DateTime? endDate;
//     try {
//       endDate = subscription['endDate'] is Timestamp
//           ? (subscription['endDate'] as Timestamp).toDate()
//           : DateTime.tryParse(subscription['endDate'].toString()) ?? DateTime.now();
//     } catch (e) {
//       print('Erreur lors de la conversion de endDate: $e');
//       endDate = DateTime.now();
//     }

//     String? subscriptionType = subscription['subscriptionType']?.toString() ?? 'Starter 1 mois';
//     Set<String> selectedGroupIds = List<String>.from(subscription['groupIds']?.cast<String>() ?? []).toSet();

//     final List<String> subscriptionTypes = [
//       'Starter 1 mois',
//       'Silver 3 mois',
//       'Gold 6 mois',
//       'Diamond 1 an',
//     ];

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setStateDialog) {
//             return AlertDialog(
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//               backgroundColor: AppColors.lightBackgroundColor,
//               title: Text(
//                 'Modifier l\'abonnement',
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.textColor,
//                 ),
//               ),
//               content: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     TextField(
//                       readOnly: true,
//                       decoration: InputDecoration(
//                         labelText: 'Date de début *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                         suffixIcon: IconButton(
//                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 20),
//                           onPressed: () async {
//                             final picked = await showDatePicker(
//                               context: context,
//                               initialDate: startDate ?? DateTime.now(),
//                               firstDate: DateTime(2025),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) {
//                                 return Theme(
//                                   data: ThemeData.light().copyWith(
//                                     colorScheme: ColorScheme.light(
//                                       primary: AppColors.accentColor,
//                                       onPrimary: AppColors.white,
//                                       surface: AppColors.lightBackgroundColor,
//                                     ),
//                                     dialogBackgroundColor: AppColors.lightBackgroundColor,
//                                   ),
//                                   child: child!,
//                                 );
//                               },
//                             );
//                             if (picked != null) {
//                               setStateDialog(() {
//                                 startDate = picked;
//                                 endDate = _calculateEndDate(picked, subscriptionType);
//                               });
//                             }
//                           },
//                         ),
//                       ),
//                       controller: TextEditingController(
//                           text: startDate != null ? DateFormat('dd/MM/yyyy').format(startDate!) : ''),
//                       style: GoogleFonts.poppins(fontSize: 12),
//                     ),
//                     const SizedBox(height: 12),
//                     TextField(
//                       readOnly: true,
//                       decoration: InputDecoration(
//                         labelText: 'Date de fin *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                         suffixIcon: IconButton(
//                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 20),
//                           onPressed: () async {
//                             final picked = await showDatePicker(
//                               context: context,
//                               initialDate: endDate ?? DateTime.now(),
//                               firstDate: DateTime(2025),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) {
//                                 return Theme(
//                                   data: ThemeData.light().copyWith(
//                                     colorScheme: ColorScheme.light(
//                                       primary: AppColors.accentColor,
//                                       onPrimary: AppColors.white,
//                                       surface: AppColors.lightBackgroundColor,
//                                     ),
//                                     dialogBackgroundColor: AppColors.lightBackgroundColor,
//                                   ),
//                                   child: child!,
//                                 );
//                               },
//                             );
//                             if (picked != null) {
//                               setStateDialog(() {
//                                 endDate = picked;
//                               });
//                             }
//                           },
//                         ),
//                       ),
//                       controller: TextEditingController(
//                           text: endDate != null ? DateFormat('dd/MM/yyyy').format(endDate!) : ''),
//                       style: GoogleFonts.poppins(fontSize: 12),
//                     ),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<String>(
//                       value: subscriptionTypes.contains(subscriptionType) ? subscriptionType : subscriptionTypes[0],
//                       decoration: InputDecoration(
//                         labelText: 'Type d\'abonnement *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(10),
//                           borderSide: BorderSide.none,
//                         ),
//                       ),
//                       items: subscriptionTypes.map((type) {
//                         return DropdownMenuItem<String>(
//                           value: type,
//                           child: Text(type, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor)),
//                         );
//                       }).toList(),
//                       onChanged: (value) {
//                         setStateDialog(() {
//                           subscriptionType = value;
//                           if (startDate != null) {
//                             endDate = _calculateEndDate(startDate, value);
//                           }
//                         });
//                       },
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Sélectionnez les groupes:',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                         color: AppColors.textColor,
//                       ),
//                     ),
//                     MultiSelectDialogField<String>(
//                       items: _groups
//                           .map((g) => MultiSelectItem<String>(g['id'] as String, g['nom'] as String))
//                           .toList(),
//                       initialValue: selectedGroupIds.toList(),
//                       title: Text('Groupes', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor)),
//                       buttonText: Text(
//                         'Sélectionnez les groupes',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: AppColors.accentColor),
//                         color: Colors.transparent,
//                       ),
//                       chipDisplay: MultiSelectChipDisplay(
//                         textStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor),
//                         chipColor: AppColors.accentColor.withOpacity(0.2),
//                       ),
//                       onConfirm: (values) {
//                         setStateDialog(() {
//                           print('Selected groups: $values');
//                           selectedGroupIds = values.toSet();
//                           print('Updated selectedGroupIds: $selectedGroupIds');
//                         });
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text(
//                     'Annuler',
//                     style: GoogleFonts.poppins(
//                       fontSize: 12,
//                       color: AppColors.secondaryTextColor,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   style: TextButton.styleFrom(
//                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     minimumSize: Size(80, 36),
//                   ),
//                 ),
//                 ElevatedButton(
//                   onPressed: () async {
//                     if (startDate == null || endDate == null || subscriptionType == null || selectedGroupIds.isEmpty) {
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('Veuillez remplir tous les champs', style: GoogleFonts.poppins(fontSize: 12))),
//                       );
//                       return;
//                     }
//                     final updatedSubscription = {
//                       'startDate': Timestamp.fromDate(startDate!),
//                       'endDate': Timestamp.fromDate(endDate!),
//                       'subscriptionType': subscriptionType,
//                       'groupIds': selectedGroupIds.toList(),
//                       'mois': DateFormat('MMMM', 'fr_FR').format(startDate!),
//                     };
//                     try {
//                       print('Mise à jour de l\'abonnement: $updatedSubscription');
//                       await DbService().updateSubscription(widget.adherentId, subscriptionId, updatedSubscription);
//                       Navigator.pop(context);
//                       _loadData();
//                     } catch (e) {
//                       print('Erreur lors de la mise à jour: $e');
//                       ScaffoldMessenger.of(context).showSnackBar(
//                         SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                       );
//                     }
//                   },
//                   child: Text(
//                     'Enregistrer',
//                     style: GoogleFonts.poppins(
//                       fontSize: 12,
//                       color: AppColors.white,
//                       fontWeight: FontWeight.w600,
//                     ),
//                   ),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.accentColor,
//                     padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     minimumSize: Size(80, 36),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     elevation: 2,
//                   ),
//                 ),
//               ],
//               actionsPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             );
//           },
//         );
//       },
//     );
//   }

//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null) return null;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 1 an': 12,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _navigateToEditAdherent() async {
//     final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//     final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//     final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//     final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//     final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           backgroundColor: AppColors.lightBackgroundColor,
//           title: Text(
//             'Modifier les informations',
//             style: GoogleFonts.poppins(
//               fontSize: 16,
//               fontWeight: FontWeight.bold,
//               color: AppColors.textColor,
//             ),
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: nomController,
//                   decoration: InputDecoration(
//                     labelText: 'Nom *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: prenomController,
//                   decoration: InputDecoration(
//                     labelText: 'Prénom *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: matriculeController,
//                   decoration: InputDecoration(
//                     labelText: 'Matricule',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   enabled: false,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: telephoneController,
//                   decoration: InputDecoration(
//                     labelText: 'Téléphone',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   keyboardType: TextInputType.phone,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: emailController,
//                   decoration: InputDecoration(
//                     labelText: 'Email *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10),
//                       borderSide: BorderSide.none,
//                     ),
//                   ),
//                   keyboardType: TextInputType.emailAddress,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text(
//                 'Annuler',
//                 style: GoogleFonts.poppins(
//                   fontSize: 12,
//                   color: AppColors.secondaryTextColor,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               style: TextButton.styleFrom(
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 minimumSize: Size(80, 36),
//               ),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires', style: GoogleFonts.poppins(fontSize: 12))),
//                   );
//                   return;
//                 }
//                 final updatedAdherent = {
//                   'nom': nomController.text.trim(),
//                   'prenom': prenomController.text.trim(),
//                   'matricule': matriculeController.text.trim(),
//                   'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                   'email': emailController.text.trim(),
//                 };
//                 try {
//                   await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                   Navigator.pop(context);
//                   _loadData();
//                 } catch (e) {
//                   ScaffoldMessenger.of(context).showSnackBar(
//                     SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                   );
//                 }
//               },
//               child: Text(
//                 'Enregistrer',
//                 style: GoogleFonts.poppins(
//                   fontSize: 12,
//                   color: AppColors.white,
//                   fontWeight: FontWeight.w600,
//                 ),
//               ),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentColor,
//                 padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 minimumSize: Size(80, 36),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(10),
//                 ),
//                 elevation: 2,
//               ),
//             ),
//           ],
//           actionsPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         );
//       },
//     );
//   }

//   Widget _buildInfoSection() {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(12),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Informations Personnelles',
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   fontWeight: FontWeight.bold,
//                   color: AppColors.textColor,
//                 ),
//               ),
//               Row(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                     onPressed: _isLoading ? null : _navigateToEditAdherent,
//                     tooltip: 'Modifier le profil',
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.add, color: AppColors.accentColor, size: 20),
//                     onPressed: _isLoading
//                         ? null
//                         : () {
//                             Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                               ),
//                             ).then((_) => _loadData());
//                           },
//                     tooltip: 'Ajouter un abonnement',
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//               ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//               : 'Non spécifiée'),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.accentColor, size: 18),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               '$label:',
//               style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//             ),
//           ),
//           Text(
//             value,
//             style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textColor),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: isActive ? AppColors.successColor.withOpacity(0.1) : AppColors.errorColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         gradient: LinearGradient(
//           colors: isActive
//               ? [AppColors.successColor.withOpacity(0.05), AppColors.lightBackgroundColor]
//               : [AppColors.errorColor.withOpacity(0.05), AppColors.lightBackgroundColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           Icon(
//             isActive ? Icons.check_circle : Icons.cancel,
//             color: isActive ? AppColors.successColor : AppColors.errorColor,
//             size: 24,
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: isActive ? AppColors.successColor : AppColors.errorColor,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

// Widget _buildSubscriptionHistorySection() {
//   if (_subscriptionHistory.isEmpty) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(12),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Text(
//         'Aucun historique de subscription',
//         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//       ),
//     );
//   }

//   final validHistory = _subscriptionHistory.where((entry) {
//     return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
//   }).toList();

//   if (validHistory.isEmpty) {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(12),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(
//             color: AppColors.shadowColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: Text(
//         'Aucun historique de subscription valide',
//         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//       ),
//     );
//   }

//   validHistory.sort((a, b) {
//     final dateA = (a['endDate'] is Timestamp)
//         ? (a['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(a['endDate'].toString()) ?? DateTime.now();
//     final dateB = (b['endDate'] is Timestamp)
//         ? (b['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(b['endDate'].toString()) ?? DateTime.now();
//     return dateB.compareTo(dateA);
//   });

//   return Container(
//     padding: const EdgeInsets.all(12),
//     decoration: BoxDecoration(
//       color: AppColors.lightBackgroundColor,
//       borderRadius: BorderRadius.circular(12),
//       gradient: AppColors.secondaryGradient,
//       boxShadow: [
//         BoxShadow(
//           color: AppColors.shadowColor.withOpacity(0.2),
//           blurRadius: 6,
//           offset: const Offset(0, 3),
//         ),
//       ],
//     ),
//     child: Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Historique des Subscriptions',
//           style: GoogleFonts.poppins(
//             fontSize: 16,
//             fontWeight: FontWeight.bold,
//             color: AppColors.textColor,
//           ),
//         ),
//         const SizedBox(height: 10),
//         ListView.builder(
//           shrinkWrap: true,
//           physics: const NeverScrollableScrollPhysics(),
//           itemCount: validHistory.length,
//           itemBuilder: (context, index) {
//             final entry = validHistory[index];
//             final startDate = (entry['startDate'] is Timestamp)
//                 ? (entry['startDate'] as Timestamp).toDate()
//                 : DateTime.tryParse(entry['startDate'].toString()) ?? DateTime.now();
//             final endDate = (entry['endDate'] is Timestamp)
//                 ? (entry['endDate'] as Timestamp).toDate()
//                 : DateTime.tryParse(entry['endDate'].toString()) ?? DateTime.now();
//             final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
//             final group1 = groupIds.isNotEmpty
//                 ? _groups.firstWhere((g) => g['id'] == groupIds[0], orElse: () => {'nom': 'Aucun'})['nom']
//                 : 'Aucun';
//             final group2 = groupIds.length > 1
//                 ? _groups.firstWhere((g) => g['id'] == groupIds[1], orElse: () => {'nom': 'Aucun'})['nom']
//                 : 'Aucun';
//             final groupNames = groupIds.map((groupId) {
//               final group = _groups.firstWhere(
//                 (g) => g['id'] == groupId,
//                 orElse: () => {'nom': 'Non trouvé'},
//               );
//               return group['nom'] as String? ?? 'Non trouvé';
//             }).toList();

//             return Padding(
//               padding: const EdgeInsets.symmetric(vertical: 6.0),
//               child: Container(
//                 padding: const EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: AppColors.white.withOpacity(0.95),
//                   borderRadius: BorderRadius.circular(12),
//                   boxShadow: [
//                     BoxShadow(
//                       color: AppColors.shadowColor.withOpacity(0.15),
//                       blurRadius: 4,
//                       offset: const Offset(0, 2),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Expanded(
//                           child: Text(
//                             'Type d\'abonnement: ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                             style: GoogleFonts.poppins(
//                               fontSize: 12,
//                               fontWeight: FontWeight.w600,
//                               color: AppColors.textColor,
//                             ),
//                           ),
//                         ),
//                         Row(
//                           children: [
//                             IconButton(
//                               icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                               onPressed: () {
//                                 print('Bouton Modifier cliqué pour entry: $entry');
//                                 _editSubscription(entry);
//                               },
//                               splashRadius: 20,
//                               tooltip: 'Modifier l\'abonnement',
//                             ),
//                             IconButton(
//                               icon: const Icon(Icons.description, color: AppColors.accentColor, size: 20),
//                               onPressed: () {
//                                 Navigator.push(
//                                   context,
//                                   MaterialPageRoute(
//                                     builder: (context) => SeanceTrackingPage(
//                                       adherentId: widget.adherentId,
//                                       adherentData: _adherentData,
//                                       subscriptionId: entry['id'],
//                                       subscriptionData: entry,
//                                     ),
//                                   ),
//                                 ).then((_) => _loadData());
//                               },
//                               splashRadius: 20,
//                               tooltip: 'Voir la fiche technique',
//                             ),
//                           ],
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       'Du ${DateFormat('dd/MM/yyyy').format(startDate.toLocal())} au ${DateFormat('dd/MM/yyyy').format(endDate.toLocal())}',
//                       style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     ),

//                     if (groupNames.isNotEmpty) ...[
//                       const SizedBox(height: 4),
//                       Text(
//                         'Groupes:',
//                         style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.secondaryTextColor),
//                       ),
//                       Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: groupNames.map((groupName) => Padding(
//                               padding: const EdgeInsets.only(left: 8.0, top: 2),
//                               child: Text(
//                                 '• $groupName',
//                                 style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                               ),
//                             )).toList(),
//                       ),
//                     ],
//                     Text(
//                       'Statut: ${_isSubscriptionActive(entry) ? 'Actif' : 'Expiré'}',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         color: _isSubscriptionActive(entry) ? AppColors.successColor : AppColors.errorColor,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ],
//     ),
//   );
// }


//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(
//             color: AppColors.white,
//             fontWeight: FontWeight.bold,
//             fontSize: 16,
//           ),
//         ),
//         flexibleSpace: Container(
//           decoration: const BoxDecoration(
//             gradient: AppColors.primaryGradient,
//           ),
//         ),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white, size: 20),
//           onPressed: () => Navigator.pop(context),
//         ),
//         elevation: 0,
//         backgroundColor: Colors.transparent,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//           : RefreshIndicator(
//               onRefresh: _loadData,
//               color: AppColors.accentColor,
//               backgroundColor: AppColors.lightBackgroundColor,
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: const EdgeInsets.all(12.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildInfoSection(),
//                     const SizedBox(height: 16),
//                     _buildSubscriptionStatusSection(),
//                     const SizedBox(height: 16),
//                     _buildSubscriptionHistorySection(),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }














///////////////////////////////////////////////////// 14/09/2025 
///
///
///
///
///
///
///

// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/Seances_Traking_Page.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:multi_select_flutter/multi_select_flutter.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [
//     {'id': 'couche', 'nom': 'Couché'},
//     {'id': 'decouche', 'nom': 'Découché'},
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = Map<String, dynamic>.from(widget.adherent);
//     _loadData();
//     _loadGroups();
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? _groups;
//       if (mounted) {
//         setState(() {
//           _groups = groups.isNotEmpty ? groups : _groups;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des groupes: $e', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.white)),
//             backgroundColor: AppColors.errorColor,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? _adherentData;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données: $e', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.white)),
//             backgroundColor: AppColors.errorColor,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     final now = DateTime.now();
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate']?.toString() ?? '') ?? now;
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate']?.toString() ?? '') ?? now;
//     return endDate.isAfter(now) && startDate.isBefore(now);
//   }

//   bool _hasActiveSubscription() {
//     return _subscriptionHistory.isNotEmpty && _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Future<void> _editSubscription(Map<String, dynamic> subscription) async {
//     final subscriptionId = subscription['id'] as String?;
//     if (subscriptionId == null) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Erreur: ID de l\'abonnement manquant', style: GoogleFonts.poppins(fontSize: 12))),
//         );
//       }
//       return;
//     }

//     var startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate']?.toString() ?? '') ?? DateTime.now();
//     DateTime? endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate']?.toString() ?? '') ?? DateTime.now();
//     String? subscriptionType = subscription['subscriptionType']?.toString() ?? 'Starter 1 mois';
//     var selectedGroupIds = (subscription['groupIds'] as List<dynamic>?)?.cast<String>()?.toSet() ?? {};

//     final subscriptionTypes = ['Starter 1 mois', 'Silver 3 mois', 'Gold 6 mois', 'Diamond 9 mois'];

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setStateDialog) {
//             return AlertDialog(
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//               backgroundColor: AppColors.lightBackgroundColor,
//               title: Text(
//                 'Modifier l\'abonnement',
//                 style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//               ),
//               content: SingleChildScrollView(
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     TextField(
//                       readOnly: true,
//                       decoration: InputDecoration(
//                         labelText: 'Date de début *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
//                         suffixIcon: IconButton(
//                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 20),
//                           onPressed: () async {
//                             final picked = await showDatePicker(
//                               context: context,
//                               initialDate: startDate,
//                               firstDate: DateTime(2025),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) => Theme(
//                                 data: ThemeData.light().copyWith(
//                                   colorScheme: ColorScheme.light(
//                                     primary: AppColors.accentColor,
//                                     onPrimary: AppColors.white,
//                                     surface: AppColors.lightBackgroundColor,
//                                   ),
//                                   dialogBackgroundColor: AppColors.lightBackgroundColor,
//                                 ),
//                                 child: child!,
//                               ),
//                             );
//                             if (picked != null && mounted) {
//                               setStateDialog(() {
//                                 startDate = picked;
//                                 endDate = _calculateEndDate(picked, subscriptionType);
//                               });
//                             }
//                           },
//                         ),
//                       ),
//                       controller: TextEditingController(text: DateFormat('dd/MM/yyyy').format(startDate)),
//                       style: GoogleFonts.poppins(fontSize: 12),
//                     ),
//                     const SizedBox(height: 12),
//                     TextField(
//                       readOnly: true,
//                       decoration: InputDecoration(
//                         labelText: 'Date de fin *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
//                         suffixIcon: IconButton(
//                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 20),
//                           onPressed: () async {
//                             final picked = await showDatePicker(
//                               context: context,
//                               initialDate: endDate,
//                               firstDate: DateTime(2025),
//                               lastDate: DateTime(2030),
//                               builder: (context, child) => Theme(
//                                 data: ThemeData.light().copyWith(
//                                   colorScheme: ColorScheme.light(
//                                     primary: AppColors.accentColor,
//                                     onPrimary: AppColors.white,
//                                     surface: AppColors.lightBackgroundColor,
//                                   ),
//                                   dialogBackgroundColor: AppColors.lightBackgroundColor,
//                                 ),
//                                 child: child!,
//                               ),
//                             );
//                             if (picked != null && mounted) {
//                               setStateDialog(() => endDate = picked);
//                             }
//                           },
//                         ),
//                       ),
//                       controller: TextEditingController(text: DateFormat('dd/MM/yyyy').format(endDate!)),
//                       style: GoogleFonts.poppins(fontSize: 12),
//                     ),
//                     const SizedBox(height: 12),
//                     DropdownButtonFormField<String>(
//                       value: subscriptionTypes.contains(subscriptionType) ? subscriptionType : subscriptionTypes[0],
//                       decoration: InputDecoration(
//                         labelText: 'Type d\'abonnement *',
//                         labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                         filled: true,
//                         fillColor: AppColors.white.withOpacity(0.9),
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
//                       ),
//                       items: subscriptionTypes.map((type) => DropdownMenuItem<String>(
//                             value: type,
//                             child: Text(type, style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor)),
//                           )).toList(),
//                       onChanged: (value) {
//                         if (value != null && mounted) {
//                           setStateDialog(() {
//                             subscriptionType = value;
//                             if (startDate != null) {
//                               endDate = _calculateEndDate(startDate, value);
//                             }
//                           });
//                         }
//                       },
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Sélectionnez les groupes:',
//                       style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textColor),
//                     ),
//                     MultiSelectDialogField<String>(
//                       items: _groups.map((g) => MultiSelectItem<String>(g['id'] as String, g['nom'] as String)).toList(),
//                       initialValue: selectedGroupIds.toList(),
//                       title: Text('Groupes', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor)),
//                       buttonText: Text(
//                         'Sélectionnez les groupes',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       decoration: BoxDecoration(
//                         borderRadius: BorderRadius.circular(10),
//                         border: Border.all(color: AppColors.accentColor),
//                         color: Colors.transparent,
//                       ),
//                       chipDisplay: MultiSelectChipDisplay(
//                         textStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor),
//                         chipColor: AppColors.accentColor.withOpacity(0.2),
//                       ),
//                       onConfirm: (values) {
//                         if (mounted) {
//                           setStateDialog(() => selectedGroupIds = values.toSet());
//                         }
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//               actions: [
//                 TextButton(
//                   onPressed: () => Navigator.pop(context),
//                   child: Text('Annuler', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor, fontWeight: FontWeight.w600)),
//                   style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), minimumSize: const Size(80, 36)),
//                 ),
//                 ElevatedButton(
//                   onPressed: () async {
//                     if (startDate == null || endDate == null || subscriptionType == null || selectedGroupIds.isEmpty) {
//                       if (mounted) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(content: Text('Veuillez remplir tous les champs', style: GoogleFonts.poppins(fontSize: 12))),
//                         );
//                       }
//                       return;
//                     }
//                     final updatedSubscription = {
//                       'startDate': Timestamp.fromDate(startDate),
//                       'endDate': Timestamp.fromDate(endDate!),
//                       'subscriptionType': subscriptionType,
//                       'groupIds': selectedGroupIds.toList(),
//                       'mois': DateFormat('MMMM', 'fr_FR').format(startDate),
//                     };
//                     try {
//                       await DbService().updateSubscription(widget.adherentId, subscriptionId, updatedSubscription);
//                       if (mounted) {
//                         Navigator.pop(context);
//                         _loadData();
//                       }
//                     } catch (e) {
//                       if (mounted) {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                         );
//                       }
//                     }
//                   },
//                   child: Text('Enregistrer', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.white, fontWeight: FontWeight.w600)),
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.accentColor,
//                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                     minimumSize: const Size(80, 36),
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                     elevation: 2,
//                   ),
//                 ),
//               ],
//               actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//             );
//           },
//         );
//       },
//     );
//   }

//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null) return null;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 9 mois': 9,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _navigateToEditAdherent() async {
//     final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//     final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//     final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//     final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//     final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           backgroundColor: AppColors.lightBackgroundColor,
//           title: Text(
//             'Modifier les informations',
//             style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//           ),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 TextField(
//                   controller: nomController,
//                   decoration: InputDecoration(
//                     labelText: 'Nom *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
//                   ),
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: prenomController,
//                   decoration: InputDecoration(
//                     labelText: 'Prénom *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
//                   ),
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: matriculeController,
//                   decoration: InputDecoration(
//                     labelText: 'Matricule',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
//                   ),
//                   enabled: false,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: telephoneController,
//                   decoration: InputDecoration(
//                     labelText: 'Téléphone',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
//                   ),
//                   keyboardType: TextInputType.phone,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//                 const SizedBox(height: 10),
//                 TextField(
//                   controller: emailController,
//                   decoration: InputDecoration(
//                     labelText: 'Email *',
//                     labelStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                     filled: true,
//                     fillColor: AppColors.white.withOpacity(0.9),
//                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
//                   ),
//                   keyboardType: TextInputType.emailAddress,
//                   style: GoogleFonts.poppins(fontSize: 12),
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('Annuler', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor, fontWeight: FontWeight.w600)),
//               style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), minimumSize: const Size(80, 36)),
//             ),
//             ElevatedButton(
//               onPressed: () async {
//                 if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                   if (mounted) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text('Les champs Nom, Prénom et Email sont obligatoires', style: GoogleFonts.poppins(fontSize: 12))),
//                     );
//                   }
//                   return;
//                 }
//                 final updatedAdherent = {
//                   'nom': nomController.text.trim(),
//                   'prenom': prenomController.text.trim(),
//                   'matricule': matriculeController.text.trim(),
//                   'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                   'email': emailController.text.trim(),
//                 };
//                 try {
//                   await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                   if (mounted) {
//                     Navigator.pop(context);
//                     _loadData();
//                   }
//                 } catch (e) {
//                   if (mounted) {
//                     ScaffoldMessenger.of(context).showSnackBar(
//                       SnackBar(content: Text('Erreur lors de la mise à jour: $e', style: GoogleFonts.poppins(fontSize: 12))),
//                     );
//                   }
//                 }
//               },
//               child: Text('Enregistrer', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.white, fontWeight: FontWeight.w600)),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentColor,
//                 padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//                 minimumSize: const Size(80, 36),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                 elevation: 2,
//               ),
//             ),
//           ],
//           actionsPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
//         );
//       },
//     );
//   }

//   Widget _buildInfoSection() {
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(12),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [
//           BoxShadow(color: AppColors.shadowColor.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 3)),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Text(
//                 'Informations Personnelles',
//                 style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//               ),
//               Row(
//                 children: [
//                   IconButton(
//                     icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                     onPressed: _isLoading ? null : _navigateToEditAdherent,
//                     tooltip: 'Modifier le profil',
//                   ),
//                   IconButton(
//                     icon: const Icon(Icons.add, color: AppColors.accentColor, size: 20),
//                     onPressed: _isLoading
//                         ? null
//                         : () => Navigator.push(
//                               context,
//                               MaterialPageRoute(
//                                 builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                               ),
//                             ).then((_) => _loadData()),
//                     tooltip: 'Ajouter un abonnement',
//                   ),
//                 ],
//               ),
//             ],
//           ),
//           const SizedBox(height: 10),
//           _buildInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié'),
//           _buildInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//               ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//               : 'Non spécifiée'),
//         ],
//       ),
//     );
//   }

//   Widget _buildInfoRow(IconData icon, String label, String value) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 6),
//       child: Row(
//         children: [
//           Icon(icon, color: AppColors.accentColor, size: 18),
//           const SizedBox(width: 10),
//           Expanded(child: Text('$label:', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor))),
//           Text(value, style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.textColor)),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     final isActive = _hasActiveSubscription();
//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: isActive ? AppColors.successColor.withOpacity(0.1) : AppColors.errorColor.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(12),
//         gradient: LinearGradient(
//           colors: isActive
//               ? [AppColors.successColor.withOpacity(0.05), AppColors.lightBackgroundColor]
//               : [AppColors.errorColor.withOpacity(0.05), AppColors.lightBackgroundColor],
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//         ),
//         boxShadow: [BoxShadow(color: const Color.fromARGB(255, 132, 238, 233).withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 3))],
//       ),
//       child: Row(
//         children: [
//           Icon(isActive ? Icons.check_circle : Icons.cancel, color: isActive ? AppColors.successColor : AppColors.errorColor, size: 24),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Text(
//               'Statut de la subscription : ${isActive ? 'Actif' : 'Expiré'}',
//               style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: isActive ? AppColors.successColor : AppColors.errorColor),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     if (_subscriptionHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(12),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [BoxShadow(color: AppColors.shadowColor.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 3))],
//         ),
//         child: Text('Aucun historique de subscription', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor)),
//       );
//     }

//     final validHistory = _subscriptionHistory.where((entry) {
//       return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
//     }).toList();

//     if (validHistory.isEmpty) {
//       return Container(
//         padding: const EdgeInsets.all(12),
//         decoration: BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.circular(12),
//           gradient: AppColors.secondaryGradient,
//           boxShadow: [BoxShadow(color: AppColors.shadowColor.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 3))],
//         ),
//         child: Text('Aucun historique de subscription valide', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor)),
//       );
//     }

//     validHistory.sort((a, b) {
//       final dateA = (a['endDate'] is Timestamp) ? (a['endDate'] as Timestamp).toDate() : DateTime.tryParse(a['endDate'].toString()) ?? DateTime.now();
//       final dateB = (b['endDate'] is Timestamp) ? (b['endDate'] as Timestamp).toDate() : DateTime.tryParse(b['endDate'].toString()) ?? DateTime.now();
//       return dateB.compareTo(dateA);
//     });

//     return Container(
//       padding: const EdgeInsets.all(12),
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: BorderRadius.circular(12),
//         gradient: AppColors.secondaryGradient,
//         boxShadow: [BoxShadow(color: AppColors.shadowColor.withOpacity(0.2), blurRadius: 6, offset: const Offset(0, 3))],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             'Historique des Subscriptions',
//             style: GoogleFonts.poppins(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.textColor),
//           ),
//           const SizedBox(height: 10),
//           ListView.builder(
//             shrinkWrap: true,
//             physics: const NeverScrollableScrollPhysics(),
//             itemCount: validHistory.length,
//             itemBuilder: (context, index) {
//               final entry = validHistory[index];
//               final startDate = (entry['startDate'] is Timestamp)
//                   ? (entry['startDate'] as Timestamp).toDate()
//                   : DateTime.tryParse(entry['startDate'].toString()) ?? DateTime.now();
//               final endDate = (entry['endDate'] is Timestamp)
//                   ? (entry['endDate'] as Timestamp).toDate()
//                   : DateTime.tryParse(entry['endDate'].toString()) ?? DateTime.now();
//               final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
//               final groupNames = groupIds.map((groupId) {
//                 final group = _groups.firstWhere((g) => g['id'] == groupId, orElse: () => {'nom': 'Non trouvé'});
//                 return group['nom'] as String? ?? 'Non trouvé';
//               }).toList();

//               return Padding(
//                 padding: const EdgeInsets.symmetric(vertical: 6.0),
//                 child: Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: AppColors.white.withOpacity(0.95),
//                     borderRadius: BorderRadius.circular(12),
//                     boxShadow: [BoxShadow(color: AppColors.shadowColor.withOpacity(0.15), blurRadius: 4, offset: const Offset(0, 2))],
//                   ),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Expanded(
//                             child: Text(
//                               'Type d\'abonnement: ${entry['subscriptionType'] ?? 'Non spécifié'}',
//                               style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.textColor),
//                             ),
//                           ),
//                           Row(
//                             children: [
//                               IconButton(
//                                 icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 20),
//                                 onPressed: _isLoading ? null : () => _editSubscription(entry),
//                                 splashRadius: 20,
//                                 tooltip: 'Modifier l\'abonnement',
//                               ),
//                               IconButton(
//                                 icon: const Icon(Icons.description, color: AppColors.accentColor, size: 20),
//                                 onPressed: _isLoading
//                                     ? null
//                                     : () => Navigator.push(
//                                           context,
//                                           MaterialPageRoute(
//                                             builder: (context) => SeanceTrackingPage(
//                                               adherentId: widget.adherentId,
//                                               subscriptionId: entry['id'],
//                                               subscriptionData: entry,
//                                             ),
//                                           ),
//                                         ).then((_) => _loadData()),
//                                 splashRadius: 20,
//                                 tooltip: 'Voir la fiche technique',
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 6),
//                       Text(
//                         'Du ${DateFormat('dd/MM/yyyy').format(startDate.toLocal())} au ${DateFormat('dd/MM/yyyy').format(endDate.toLocal())}',
//                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                       ),
//                       if (groupNames.isNotEmpty) ...[
//                         const SizedBox(height: 4),
//                         Text(
//                           'Groupes:',
//                           style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: AppColors.secondaryTextColor),
//                         ),
//                         Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: groupNames.map((groupName) => Padding(
//                                 padding: const EdgeInsets.only(left: 8.0, top: 2),
//                                 child: Text('• $groupName', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor)),
//                               )).toList(),
//                         ),
//                       ],
//                       Text(
//                         'Statut: ${_isSubscriptionActive(entry) ? 'Actif' : 'Expiré'}',
//                         style: GoogleFonts.poppins(
//                           fontSize: 12,
//                           color: _isSubscriptionActive(entry) ? AppColors.successColor : AppColors.errorColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: AppBar(
//         title: Text(
//           'Profil de ${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//           style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 16),
//         ),
//         flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white, size: 20),
//           onPressed: () => Navigator.pop(context),
//         ),
//         elevation: 0,
//         backgroundColor: Colors.transparent,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//           : RefreshIndicator(
//               onRefresh: _loadData,
//               color: AppColors.accentColor,
//               backgroundColor: AppColors.lightBackgroundColor,
//               child: SingleChildScrollView(
//                 physics: const AlwaysScrollableScrollPhysics(),
//                 padding: const EdgeInsets.all(12.0),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     _buildInfoSection(),
//                     const SizedBox(height: 16),
//                     _buildSubscriptionStatusSection(),
//                     const SizedBox(height: 16),
//                     _buildSubscriptionHistorySection(),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }










// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/Seances_Traking_Page.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:multi_select_flutter/multi_select_flutter.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> with TickerProviderStateMixin {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [
//     {'id': 'couche', 'nom': 'Couché'},
//     {'id': 'decouche', 'nom': 'Découché'},
//   ];

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = Map<String, dynamic>.from(widget.adherent);

//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 600), // Réduit pour plus de fluidité
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeInOut,
//     ));

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.2), // Animation plus subtile
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeOutCubic,
//     ));

//     _loadData();
//     _loadGroups();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? _groups;
//       if (mounted) {
//         setState(() {
//           _groups = groups.isNotEmpty ? groups : _groups;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         _showModernSnackBar('Erreur lors du chargement des groupes: $e', isError: true);
//       }
//     }
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? _adherentData;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _isLoading = false;
//         });
//         _animationController.forward();
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => _isLoading = false);
//         _showModernSnackBar('Erreur lors du chargement des données: $e', isError: true);
//       }
//     }
//   }

//   void _showModernSnackBar(String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             Icon(
//               isError ? Icons.error_outline : Icons.check_circle_outline,
//               color: Colors.white,
//               size: 18, // Réduit
//             ),
//             const SizedBox(width: 8), // Réduit
//             Expanded(
//               child: Text(
//                 message,
//                 style: GoogleFonts.poppins(
//                   fontSize: 12, // Réduit
//                   color: Colors.white,
//                   fontWeight: FontWeight.w500,
//                 ),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: isError ? Colors.red[600] : Colors.green[600],
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         margin: const EdgeInsets.all(12), // Réduit
//         duration: const Duration(seconds: 3),
//         elevation: 6, // Réduit
//       ),
//     );
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     final now = DateTime.now();
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate']?.toString() ?? '') ?? now;
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate']?.toString() ?? '') ?? now;
//     return endDate.isAfter(now) && startDate.isBefore(now);
//   }

//   bool _hasActiveSubscription() {
//     return _subscriptionHistory.isNotEmpty && _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Future<void> _editSubscription(Map<String, dynamic> subscription) async {
//     final subscriptionId = subscription['id'] as String?;
//     if (subscriptionId == null) {
//       _showModernSnackBar('Erreur: ID de l\'abonnement manquant', isError: true);
//       return;
//     }

//     var startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate']?.toString() ?? '') ?? DateTime.now();
//     DateTime? endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate']?.toString() ?? '') ?? DateTime.now();
//     String subscriptionType = subscription['subscriptionType']?.toString() ?? 'Starter 1 mois';
//     var selectedGroupIds = (subscription['groupIds'] as List<dynamic>?)?.cast<String>()?.toSet() ?? {};

//     const subscriptionTypes = ['Starter 1 mois', 'Silver 3 mois', 'Gold 6 mois', 'Diamond 9 mois'];

//     await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setStateDialog) {
//             return Dialog(
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//               elevation: 12,
//               child: Container(
//                 constraints: const BoxConstraints(maxWidth: 450),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(16),
//                   color: Colors.white, // Gradient simplifié pour performances
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(16), // Réduit
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [AppColors.accentColor, AppColors.accentColor.withOpacity(0.9)],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: const BorderRadius.only(
//                           topLeft: Radius.circular(16),
//                           topRight: Radius.circular(16),
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(6),
//                             decoration: BoxDecoration(
//                               color: Colors.white.withOpacity(0.2),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             child: const Icon(Icons.edit, color: Colors.white, size: 20),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               'Modifier l\'abonnement',
//                               style: GoogleFonts.poppins(
//                                 fontSize: 16, // Réduit
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.all(16), // Réduit
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _buildModernTextField(
//                             label: 'Date de début',
//                             value: DateFormat('dd/MM/yyyy').format(startDate),
//                             icon: Icons.calendar_today,
//                             readOnly: true,
//                             onTap: () async {
//                               final picked = await showDatePicker(
//                                 context: context,
//                                 initialDate: startDate,
//                                 firstDate: DateTime(2025),
//                                 lastDate: DateTime(2030),
//                                 builder: (context, child) => _buildDatePickerTheme(child!),
//                               );
//                               if (picked != null && mounted) {
//                                 setStateDialog(() {
//                                   startDate = picked;
//                                   endDate = _calculateEndDate(picked, subscriptionType);
//                                 });
//                               }
//                             },
//                           ),
//                           const SizedBox(height: 12), // Réduit
//                           _buildModernTextField(
//                             label: 'Date de fin',
//                             value: DateFormat('dd/MM/yyyy').format(endDate!),
//                             icon: Icons.calendar_today,
//                             readOnly: true,
//                             onTap: () async {
//                               final picked = await showDatePicker(
//                                 context: context,
//                                 initialDate: endDate,
//                                 firstDate: DateTime(2025),
//                                 lastDate: DateTime(2030),
//                                 builder: (context, child) => _buildDatePickerTheme(child!),
//                               );
//                               if (picked != null && mounted) {
//                                 setStateDialog(() => endDate = picked);
//                               }
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           _buildModernDropdown(
//                             label: 'Type d\'abonnement',
//                             value: subscriptionTypes.contains(subscriptionType) ? subscriptionType : subscriptionTypes[0],
//                             items: subscriptionTypes,
//                             onChanged: (value) {
//                               if (value != null && mounted) {
//                                 setStateDialog(() {
//                                   subscriptionType = value;
//                                   endDate = _calculateEndDate(startDate, value);
//                                 });
//                               }
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           _buildGroupSelector(selectedGroupIds, (values) {
//                             if (mounted) {
//                               setStateDialog(() => selectedGroupIds = values.toSet());
//                             }
//                           }),
//                         ],
//                       ),
//                     ),
//                     Container(
//                       padding: const EdgeInsets.all(16), // Réduit
//                       decoration: BoxDecoration(
//                         color: Colors.grey[50],
//                         borderRadius: const BorderRadius.only(
//                           bottomLeft: Radius.circular(16),
//                           bottomRight: Radius.circular(16),
//                         ),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           _buildActionButton(
//                             label: 'Annuler',
//                             onPressed: () => Navigator.pop(context),
//                             isSecondary: true,
//                           ),
//                           const SizedBox(width: 8),
//                           _buildActionButton(
//                             label: 'Enregistrer',
//                             onPressed: () async {
//                               if (startDate == null || endDate == null || subscriptionType.isEmpty || selectedGroupIds.isEmpty) {
//                                 _showModernSnackBar('Veuillez remplir tous les champs', isError: true);
//                                 return;
//                               }
//                               final updatedSubscription = {
//                                 'startDate': Timestamp.fromDate(startDate),
//                                 'endDate': Timestamp.fromDate(endDate!),
//                                 'subscriptionType': subscriptionType,
//                                 'groupIds': selectedGroupIds.toList(),
//                                 'mois': DateFormat('MMMM', 'fr_FR').format(startDate),
//                               };
//                               try {
//                                 await DbService().updateSubscription(widget.adherentId, subscriptionId, updatedSubscription);
//                                 if (mounted) {
//                                   Navigator.pop(context);
//                                   _loadData();
//                                   _showModernSnackBar('Abonnement mis à jour avec succès!');
//                                 }
//                               } catch (e) {
//                                 _showModernSnackBar('Erreur lors de la mise à jour: $e', isError: true);
//                               }
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildDatePickerTheme(Widget child) {
//     return Theme(
//       data: ThemeData.light().copyWith(
//         colorScheme: ColorScheme.light(
//           primary: AppColors.accentColor,
//           onPrimary: Colors.white,
//           surface: Colors.white,
//         ),
//         dialogBackgroundColor: Colors.white,
//       ),
//       child: child,
//     );
//   }

//   Widget _buildModernTextField({
//     required String label,
//     required String value,
//     required IconData icon,
//     bool readOnly = false,
//     VoidCallback? onTap,
//     TextInputType? keyboardType,
//     TextEditingController? controller,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12), // Réduit
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: TextField(
//         controller: controller ?? TextEditingController(text: value),
//         readOnly: readOnly,
//         onTap: onTap,
//         keyboardType: keyboardType,
//         style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500), // Réduit
//         decoration: InputDecoration(
//           labelText: label,
//           labelStyle: GoogleFonts.poppins(
//             fontSize: 12, // Réduit
//             color: Colors.grey[600],
//             fontWeight: FontWeight.w500,
//           ),
//           prefixIcon: Container(
//             margin: const EdgeInsets.all(8), // Réduit
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, color: AppColors.accentColor, size: 18), // Réduit
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16), // Réduit
//         ),
//       ),
//     );
//   }

//   Widget _buildModernDropdown({
//     required String label,
//     required String value,
//     required List<String> items,
//     required ValueChanged<String?> onChanged,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: DropdownButtonFormField<String>(
//         value: value,
//         decoration: InputDecoration(
//           labelText: label,
//           labelStyle: GoogleFonts.poppins(
//             fontSize: 12, // Réduit
//             color: Colors.grey[600],
//             fontWeight: FontWeight.w500,
//           ),
//           prefixIcon: Container(
//             margin: const EdgeInsets.all(8),
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(Icons.subscriptions, color: AppColors.accentColor, size: 18),
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
//         ),
//         items: items.map((type) => DropdownMenuItem<String>(
//           value: type,
//           child: Text(
//             type,
//             style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
//           ),
//         )).toList(),
//         onChanged: onChanged,
//         dropdownColor: Colors.white,
//         elevation: 6,
//         iconEnabledColor: AppColors.accentColor,
//       ),
//     );
//   }

//   Widget _buildGroupSelector(Set<String> selectedGroupIds, ValueChanged<List<String>> onChanged) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Groupes',
//           style: GoogleFonts.poppins(
//             fontSize: 12, // Réduit
//             fontWeight: FontWeight.w600,
//             color: Colors.grey[700],
//           ),
//         ),
//         const SizedBox(height: 6), // Réduit
//         Container(
//           decoration: BoxDecoration(
//             color: Colors.grey[50],
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: Colors.grey[200]!),
//           ),
//           child: MultiSelectDialogField<String>(
//             items: _groups.map((g) => MultiSelectItem<String>(g['id'] as String, g['nom'] as String)).toList(),
//             initialValue: selectedGroupIds.toList(),
//             title: Text('Sélectionnez les groupes', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
//             buttonText: Text(
//               selectedGroupIds.isEmpty ? 'Sélectionnez les groupes' : '${selectedGroupIds.length} groupe(s) sélectionné(s)',
//               style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
//             ),
//             buttonIcon: Icon(Icons.group, color: AppColors.accentColor, size: 18),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: Colors.transparent),
//             ),
//             chipDisplay: MultiSelectChipDisplay(
//               textStyle: GoogleFonts.poppins(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w500),
//               chipColor: AppColors.accentColor,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//             ),
//             onConfirm: onChanged,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildActionButton({
//     required String label,
//     required VoidCallback onPressed,
//     bool isSecondary = false,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//         boxShadow: isSecondary ? null : [
//           BoxShadow(
//             color: AppColors.accentColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: isSecondary ? Colors.grey[200] : AppColors.accentColor,
//           foregroundColor: isSecondary ? Colors.grey[700] : Colors.white,
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10), // Réduit
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//           elevation: isSecondary ? 0 : 3,
//         ),
//         child: Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontSize: 12, // Réduit
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }

//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null || subscriptionType.isEmpty) return null;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 9 mois': 9,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _navigateToEditAdherent() async {
//     final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//     final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//     final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//     final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//     final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//     await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           elevation: 12,
//           child: Container(
//             constraints: const BoxConstraints(maxWidth: 450),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(16),
//               color: Colors.white,
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [AppColors.accentColor, AppColors.accentColor.withOpacity(0.9)],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: const BorderRadius.only(
//                       topLeft: Radius.circular(16),
//                       topRight: Radius.circular(16),
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(6),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: const Icon(Icons.person, color: Colors.white, size: 20),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Text(
//                           'Modifier le profil',
//                           style: GoogleFonts.poppins(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     children: [
//                       _buildModernTextField(
//                         label: 'Nom',
//                         value: '',
//                         icon: Icons.person,
//                         controller: nomController,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Prénom',
//                         value: '',
//                         icon: Icons.person_outline,
//                         controller: prenomController,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Matricule',
//                         value: '',
//                         icon: Icons.confirmation_number,
//                         controller: matriculeController,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Téléphone',
//                         value: '',
//                         icon: Icons.phone,
//                         controller: telephoneController,
//                         keyboardType: TextInputType.phone,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Email',
//                         value: '',
//                         icon: Icons.email,
//                         controller: emailController,
//                         keyboardType: TextInputType.emailAddress,
//                       ),
//                     ],
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[50],
//                     borderRadius: const BorderRadius.only(
//                       bottomLeft: Radius.circular(16),
//                       bottomRight: Radius.circular(16),
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       _buildActionButton(
//                         label: 'Annuler',
//                         onPressed: () => Navigator.pop(context),
//                         isSecondary: true,
//                       ),
//                       const SizedBox(width: 8),
//                       _buildActionButton(
//                         label: 'Enregistrer',
//                         onPressed: () async {
//                           if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                             _showModernSnackBar('Les champs Nom, Prénom et Email sont obligatoires', isError: true);
//                             return;
//                           }
//                           final updatedAdherent = {
//                             'nom': nomController.text.trim(),
//                             'prenom': prenomController.text.trim(),
//                             'matricule': matriculeController.text.trim(),
//                             'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                             'email': emailController.text.trim(),
//                           };
//                           try {
//                             await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                             if (mounted) {
//                               Navigator.pop(context);
//                               _loadData();
//                               _showModernSnackBar('Profil mis à jour avec succès!');
//                             }
//                           } catch (e) {
//                             _showModernSnackBar('Erreur lors de la mise à jour: $e', isError: true);
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildInfoSection() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isMobile = constraints.maxWidth < 400;
//         final dynamicPadding = isMobile ? 12.0 : 16.0;
//         final iconSize = isMobile ? 16.0 : 18.0;
//         final fontSizeTitle = isMobile ? 14.0 : 16.0;
//         final fontSizeLabel = isMobile ? 10.0 : 11.0;
//         final fontSizeValue = isMobile ? 12.0 : 13.0;
//         final rowSpacing = isMobile ? 6.0 : 8.0;
//         final iconMargin = isMobile ? 8.0 : 12.0;

//         return SlideTransition(
//           position: _slideAnimation,
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: Container(
//               padding: EdgeInsets.all(dynamicPadding),
//               decoration: BoxDecoration(
//                 color: Colors.white, // Gradient simplifié
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 10, // Réduit
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Container(
//                         padding: EdgeInsets.all(isMobile ? 8.0 : 10.0),
//                         decoration: BoxDecoration(
//                           color: AppColors.accentColor,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Icon(Icons.person, color: Colors.white, size: iconSize),
//                       ),
//                       SizedBox(width: isMobile ? 8.0 : 12.0),
//                       Expanded(
//                         child: Text(
//                           'Informations Personnelles',
//                           style: GoogleFonts.poppins(
//                             fontSize: fontSizeTitle,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.grey[800],
//                           ),
//                         ),
//                       ),
//                       if (!isMobile)
//                         Container(
//                           decoration: BoxDecoration(
//                             color: AppColors.accentColor.withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               IconButton(
//                                 icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 18),
//                                 onPressed: _isLoading ? null : _navigateToEditAdherent,
//                                 tooltip: 'Modifier le profil',
//                               ),
//                               IconButton(
//                                 icon: const Icon(Icons.add, color: AppColors.accentColor, size: 18),
//                                 onPressed: _isLoading
//                                     ? null
//                                     : () => Navigator.push(
//                                           context,
//                                           MaterialPageRoute(
//                                             builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                                           ),
//                                         ).then((_) => _loadData()),
//                                 tooltip: 'Ajouter un abonnement',
//                               ),
//                             ],
//                           ),
//                         )
//                       else
//                         PopupMenuButton(
//                           icon: Icon(Icons.more_vert, color: AppColors.accentColor, size: 18),
//                           onSelected: (value) {
//                             if (value == 'edit') {
//                               _navigateToEditAdherent();
//                             } else if (value == 'add') {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                                 ),
//                               ).then((_) => _loadData());
//                             }
//                           },
//                           itemBuilder: (context) => [
//                             PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 16), SizedBox(width: 8), Text('Modifier')])),
//                             PopupMenuItem(value: 'add', child: Row(children: [Icon(Icons.add, size: 16), SizedBox(width: 8), Text('Ajouter abonnement')])),
//                           ],
//                         ),
//                     ],
//                   ),
//                   SizedBox(height: isMobile ? 8.0 : 12.0),
//                   _buildModernInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//                       ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//                       : 'Non spécifiée', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildModernInfoRow(IconData icon, String label, String value, double iconSize, double fontSizeLabel, double fontSizeValue, double iconMargin) {
//     return Container(
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, color: AppColors.accentColor, size: iconSize),
//           ),
//           SizedBox(width: iconMargin),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: GoogleFonts.poppins(
//                     fontSize: fontSizeLabel,
//                     color: Colors.grey[600],
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value,
//                   style: GoogleFonts.poppins(
//                     fontSize: fontSizeValue,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.grey[800],
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isMobile = constraints.maxWidth < 400;
//         final dynamicPadding = isMobile ? 12.0 : 16.0;
//         final iconSize = isMobile ? 24.0 : 26.0;
//         final fontSizeLabel = isMobile ? 10.0 : 11.0;
//         final fontSizeValue = isMobile ? 16.0 : 18.0;

//         final isActive = _hasActiveSubscription();
//         return SlideTransition(
//           position: _slideAnimation,
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: Container(
//               padding: EdgeInsets.all(dynamicPadding),
//               decoration: BoxDecoration(
//                 color: isActive ? Colors.green[50] : Colors.red[50], // Gradient simplifié
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: (isActive ? Colors.green : Colors.red).withOpacity(0.15),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: isActive ? Colors.green[400] : Colors.red[400],
//                       borderRadius: BorderRadius.circular(16),
//                       boxShadow: [
//                         BoxShadow(
//                           color: (isActive ? Colors.green : Colors.red).withOpacity(0.2),
//                           blurRadius: 6,
//                           offset: const Offset(0, 3),
//                         ),
//                       ],
//                     ),
//                     child: Icon(
//                       isActive ? Icons.check_circle : Icons.cancel,
//                       color: Colors.white,
//                       size: iconSize,
//                     ),
//                   ),
//                   SizedBox(width: isMobile ? 12.0 : 16.0),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Statut de l\'abonnement',
//                           style: GoogleFonts.poppins(
//                             fontSize: fontSizeLabel,
//                             color: Colors.grey[600],
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         const SizedBox(height: 2),
//                         Text(
//                           isActive ? 'ACTIF' : 'EXPIRÉ',
//                           style: GoogleFonts.poppins(
//                             fontSize: fontSizeValue,
//                             fontWeight: FontWeight.bold,
//                             color: isActive ? Colors.green[700] : Colors.red[700],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isMobile = constraints.maxWidth < 400;
//         final dynamicPadding = isMobile ? 12.0 : 16.0;
//         final iconSize = isMobile ? 16.0 : 18.0;
//         final fontSizeTitle = isMobile ? 14.0 : 16.0;
//         final fontSizeLabel = isMobile ? 10.0 : 11.0;
//         final fontSizeValue = isMobile ? 12.0 : 13.0;

//         if (_subscriptionHistory.isEmpty) {
//           return SlideTransition(
//             position: _slideAnimation,
//             child: FadeTransition(
//               opacity: _fadeAnimation,
//               child: Container(
//                 padding: EdgeInsets.all(dynamicPadding),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.05),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[100],
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: Icon(
//                         Icons.history,
//                         color: Colors.grey[400],
//                         size: isMobile ? 32.0 : 36.0,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Aucun historique',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeTitle,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                     Text(
//                       'Aucune subscription n\'a été trouvée',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeLabel,
//                         color: Colors.grey[500],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }

//         final validHistory = _subscriptionHistory.where((entry) {
//           return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
//         }).toList();

//         if (validHistory.isEmpty) {
//           return SlideTransition(
//             position: _slideAnimation,
//             child: FadeTransition(
//               opacity: _fadeAnimation,
//               child: Container(
//                 padding: EdgeInsets.all(dynamicPadding),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.05),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.orange[100],
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: Icon(
//                         Icons.warning,
//                         color: Colors.orange[400],
//                         size: isMobile ? 32.0 : 36.0,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Données invalides',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeTitle,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                     Text(
//                       'Aucune subscription valide trouvée',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeLabel,
//                         color: Colors.grey[500],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }

//         validHistory.sort((a, b) {
//           final dateA = (a['endDate'] is Timestamp) ? (a['endDate'] as Timestamp).toDate() : DateTime.tryParse(a['endDate'].toString()) ?? DateTime.now();
//           final dateB = (b['endDate'] is Timestamp) ? (b['endDate'] as Timestamp).toDate() : DateTime.tryParse(b['endDate'].toString()) ?? DateTime.now();
//           return dateB.compareTo(dateA);
//         });

//         return SlideTransition(
//           position: _slideAnimation,
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: Container(
//               padding: EdgeInsets.all(dynamicPadding),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           color: AppColors.accentColor,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: const Icon(Icons.history, color: Colors.white, size: 20),
//                       ),
//                       SizedBox(width: isMobile ? 8.0 : 12.0),
//                       Text(
//                         'Historique des Abonnements',
//                         style: GoogleFonts.poppins(
//                           fontSize: fontSizeTitle,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.grey[800],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   ListView.builder(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: validHistory.length,
//                     itemBuilder: (context, index) {
//                       final entry = validHistory[index];
//                       final startDate = (entry['startDate'] is Timestamp)
//                           ? (entry['startDate'] as Timestamp).toDate()
//                           : DateTime.tryParse(entry['startDate'].toString()) ?? DateTime.now();
//                       final endDate = (entry['endDate'] is Timestamp)
//                           ? (entry['endDate'] as Timestamp).toDate()
//                           : DateTime.tryParse(entry['endDate'].toString()) ?? DateTime.now();
//                       final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
//                       final groupNames = groupIds.map((groupId) {
//                         final group = _groups.firstWhere((g) => g['id'] == groupId, orElse: () => {'nom': 'Non trouvé'});
//                         return group['nom'] as String? ?? 'Non trouvé';
//                       }).toList();
//                       final isActive = _isSubscriptionActive(entry);

//                       return Container(
//                         margin: const EdgeInsets.only(bottom: 12),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                             color: isActive ? Colors.green[200]! : Colors.grey[200]!,
//                             width: 1,
//                           ),
//                           boxShadow: [
//                             BoxShadow(
//                               color: isActive ? Colors.green.withOpacity(0.1) : Colors.black.withOpacity(0.05),
//                               blurRadius: 6,
//                               offset: const Offset(0, 3),
//                             ),
//                           ],
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.all(12),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 children: [
//                                   Container(
//                                     padding: const EdgeInsets.all(6),
//                                     decoration: BoxDecoration(
//                                       color: isActive ? Colors.green[100] : Colors.grey[100],
//                                       borderRadius: BorderRadius.circular(8),
//                                     ),
//                                     child: Icon(
//                                       isActive ? Icons.check_circle : Icons.access_time,
//                                       color: isActive ? Colors.green[600] : Colors.grey[600],
//                                       size: iconSize,
//                                     ),
//                                   ),
//                                   const SizedBox(width: 8),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           entry['subscriptionType'] ?? 'Non spécifié',
//                                           style: GoogleFonts.poppins(
//                                             fontSize: fontSizeValue,
//                                             fontWeight: FontWeight.bold,
//                                             color: Colors.grey[800],
//                                           ),
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                         Text(
//                                           'Du ${DateFormat('dd/MM/yyyy').format(startDate.toLocal())} au ${DateFormat('dd/MM/yyyy').format(endDate.toLocal())}',
//                                           style: GoogleFonts.poppins(
//                                             fontSize: fontSizeLabel,
//                                             color: Colors.grey[600],
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                   Container(
//                                     padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                                     decoration: BoxDecoration(
//                                       color: isActive ? Colors.green[100] : Colors.red[100],
//                                       borderRadius: BorderRadius.circular(16),
//                                     ),
//                                     child: Text(
//                                       isActive ? 'ACTIF' : 'EXPIRÉ',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: 10,
//                                         fontWeight: FontWeight.bold,
//                                         color: isActive ? Colors.green[700] : Colors.red[700],
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               if (groupNames.isNotEmpty) ...[
//                                 const SizedBox(height: 8),
//                                 Wrap(
//                                   spacing: 6,
//                                   runSpacing: 4,
//                                   children: groupNames.map((groupName) => Container(
//                                     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
//                                     decoration: BoxDecoration(
//                                       color: AppColors.accentColor.withOpacity(0.1),
//                                       borderRadius: BorderRadius.circular(10),
//                                       border: Border.all(color: AppColors.accentColor.withOpacity(0.3)),
//                                     ),
//                                     child: Text(
//                                       groupName,
//                                       style: GoogleFonts.poppins(
//                                         fontSize: 10,
//                                         fontWeight: FontWeight.w500,
//                                         color: AppColors.accentColor,
//                                       ),
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   )).toList(),
//                                 ),
//                               ],
//                               const SizedBox(height: 8),
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.end,
//                                 children: [
//                                   if (!isMobile)
//                                     Row(
//                                       children: [
//                                         Container(
//                                           decoration: BoxDecoration(
//                                             color: Colors.grey[100],
//                                             borderRadius: BorderRadius.circular(8),
//                                           ),
//                                           child: IconButton(
//                                             icon: Icon(Icons.edit, color: AppColors.accentColor, size: 16),
//                                             onPressed: _isLoading ? null : () => _editSubscription(entry),
//                                             tooltip: 'Modifier l\'abonnement',
//                                             splashRadius: 18,
//                                           ),
//                                         ),
//                                         const SizedBox(width: 6),
//                                         Container(
//                                           decoration: BoxDecoration(
//                                             color: Colors.grey[100],
//                                             borderRadius: BorderRadius.circular(8),
//                                           ),
//                                           child: IconButton(
//                                             icon: Icon(Icons.description, color: AppColors.accentColor, size: 16),
//                                             onPressed: _isLoading
//                                                 ? null
//                                                 : () => Navigator.push(
//                                                       context,
//                                                       MaterialPageRoute(
//                                                         builder: (context) => SeanceTrackingPage(
//                                                           adherentId: widget.adherentId,
//                                                           subscriptionId: entry['id'],
//                                                           subscriptionData: entry,
//                                                         ),
//                                                       ),
//                                                     ).then((_) => _loadData()),
//                                             tooltip: 'Voir la fiche technique',
//                                             splashRadius: 18,
//                                           ),
//                                         ),
//                                       ],
//                                     )
//                                   else
//                                     PopupMenuButton(
//                                       icon: Icon(Icons.more_vert, color: AppColors.accentColor, size: 18),
//                                       onSelected: (value) {
//                                         if (value == 'edit') {
//                                           _editSubscription(entry);
//                                         } else if (value == 'view') {
//                                           Navigator.push(
//                                             context,
//                                             MaterialPageRoute(
//                                               builder: (context) => SeanceTrackingPage(
//                                                 adherentId: widget.adherentId,
//                                                 subscriptionId: entry['id'],
//                                                 subscriptionData: entry,
//                                               ),
//                                             ),
//                                           ).then((_) => _loadData());
//                                         }
//                                       },
//                                       itemBuilder: (context) => [
//                                         PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 16), SizedBox(width: 8), Text('Modifier')])),
//                                         PopupMenuItem(value: 'view', child: Row(children: [Icon(Icons.description, size: 16), SizedBox(width: 8), Text('Fiche technique')])),
//                                       ],
//                                     ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       body: CustomScrollView(
//         slivers: [
//           SliverAppBar(
//             expandedHeight: 100, // Réduit
//             floating: false,
//             pinned: true,
//             elevation: 0,
//             backgroundColor: Colors.transparent,
//             flexibleSpace: FlexibleSpaceBar(
//               background: Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       AppColors.accentColor,
//                       AppColors.accentColor.withOpacity(0.9),
//                     ],
//                   ),
//                 ),
//                 child: SafeArea(
//                   child: Padding(
//                     padding: const EdgeInsets.all(16), // Réduit
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         Text(
//                           'Profil Adhérent',
//                           style: GoogleFonts.poppins(
//                             fontSize: 12, // Réduit
//                             color: Colors.white.withOpacity(0.9),
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           '${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//                           style: GoogleFonts.poppins(
//                             fontSize: 18, // Réduit
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             leading: Container(
//               margin: const EdgeInsets.all(6),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: IconButton(
//                 icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
//                 onPressed: () => Navigator.pop(context),
//               ),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: _isLoading
//                 ? Container(
//                     height: MediaQuery.of(context).size.height * 0.5, // Réduit
//                     child: Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(16),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.05),
//                                   blurRadius: 10,
//                                   offset: const Offset(0, 4),
//                                 ),
//                               ],
//                             ),
//                             child: CircularProgressIndicator(
//                               color: AppColors.accentColor,
//                               strokeWidth: 2,
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           Text(
//                             'Chargement des données...',
//                             style: GoogleFonts.poppins(
//                               fontSize: 12,
//                               color: Colors.grey[600],
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   )
//                 : RefreshIndicator(
//                     onRefresh: _loadData,
//                     color: AppColors.accentColor,
//                     backgroundColor: Colors.white,
//                     child: Padding(
//                       padding: const EdgeInsets.all(12.0), // Réduit
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _buildInfoSection(),
//                           const SizedBox(height: 12), // Réduit
//                           _buildSubscriptionStatusSection(),
//                           const SizedBox(height: 12),
//                           _buildSubscriptionHistorySection(),
//                           const SizedBox(height: 20), // Réduit
//                         ],
//                       ),
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }










// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/Seances_Traking_Page.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:multi_select_flutter/multi_select_flutter.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> with TickerProviderStateMixin {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [
//     {'id': 'couche', 'nom': 'Couché'},
//     {'id': 'decouche', 'nom': 'Découché'},
//   ];

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = Map<String, dynamic>.from(widget.adherent);

//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeInOut,
//     ));

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.2),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeOutCubic,
//     ));

//     _loadData();
//     _loadGroups();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? _groups;
//       if (mounted) {
//         setState(() {
//           _groups = groups.isNotEmpty ? groups : _groups;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         _showModernSnackBar('Erreur lors du chargement des groupes: $e', isError: true);
//       }
//     }
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? _adherentData;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _isLoading = false;
//         });
//         _animationController.forward();
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => _isLoading = false);
//         _showModernSnackBar('Erreur lors du chargement des données: $e', isError: true);
//       }
//     }
//   }

//   void _showModernSnackBar(String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             Icon(
//               isError ? Icons.error_outline : Icons.check_circle_outline,
//               color: Colors.white,
//               size: 18,
//             ),
//             const SizedBox(width: 8),
//             Expanded(
//               child: Text(
//                 message,
//                 style: GoogleFonts.poppins(
//                   fontSize: 12,
//                   color: Colors.white,
//                   fontWeight: FontWeight.w500,
//                 ),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: isError ? Colors.red[600] : Colors.green[600],
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         margin: const EdgeInsets.all(12),
//         duration: const Duration(seconds: 3),
//         elevation: 6,
//       ),
//     );
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     final now = DateTime.now();
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate']?.toString() ?? '') ?? now;
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate']?.toString() ?? '') ?? now;
//     return endDate.isAfter(now) && startDate.isBefore(now);
//   }

//   bool _hasActiveSubscription() {
//     return _subscriptionHistory.isNotEmpty && _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Future<void> _editSubscription(Map<String, dynamic> subscription) async {
//     final subscriptionId = subscription['id'] as String?;
//     if (subscriptionId == null) {
//       _showModernSnackBar('Erreur: ID de l\'abonnement manquant', isError: true);
//       return;
//     }

//     var startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate']?.toString() ?? '') ?? DateTime.now();
//     DateTime? endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate']?.toString() ?? '') ?? DateTime.now();
//     String subscriptionType = subscription['subscriptionType']?.toString() ?? 'Starter 1 mois';
//     var selectedGroupIds = (subscription['groupIds'] as List<dynamic>?)?.cast<String>()?.toSet() ?? {};

//     const subscriptionTypes = ['Starter 1 mois', 'Silver 3 mois', 'Gold 6 mois', 'Diamond 9 mois'];

//     await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setStateDialog) {
//             return Dialog(
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//               elevation: 12,
//               child: Container(
//                 constraints: const BoxConstraints(maxWidth: 450),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(16),
//                   color: Colors.white,
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [AppColors.accentColor, AppColors.accentColor.withOpacity(0.9)],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: const BorderRadius.only(
//                           topLeft: Radius.circular(16),
//                           topRight: Radius.circular(16),
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(6),
//                             decoration: BoxDecoration(
//                               color: Colors.white.withOpacity(0.2),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             child: const Icon(Icons.edit, color: Colors.white, size: 20),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               'Modifier l\'abonnement',
//                               style: GoogleFonts.poppins(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.all(16),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _buildModernTextField(
//                             label: 'Date de début',
//                             value: DateFormat('dd/MM/yyyy').format(startDate),
//                             icon: Icons.calendar_today,
//                             readOnly: true,
//                             onTap: () async {
//                               final picked = await showDatePicker(
//                                 context: context,
//                                 initialDate: startDate,
//                                 firstDate: DateTime(2025),
//                                 lastDate: DateTime(2030),
//                                 builder: (context, child) => _buildDatePickerTheme(child!),
//                               );
//                               if (picked != null && mounted) {
//                                 setStateDialog(() {
//                                   startDate = picked;
//                                   endDate = _calculateEndDate(picked, subscriptionType);
//                                 });
//                               }
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           _buildModernTextField(
//                             label: 'Date de fin',
//                             value: DateFormat('dd/MM/yyyy').format(endDate!),
//                             icon: Icons.calendar_today,
//                             readOnly: true,
//                             onTap: () async {
//                               final picked = await showDatePicker(
//                                 context: context,
//                                 initialDate: endDate,
//                                 firstDate: DateTime(2025),
//                                 lastDate: DateTime(2030),
//                                 builder: (context, child) => _buildDatePickerTheme(child!),
//                               );
//                               if (picked != null && mounted) {
//                                 setStateDialog(() => endDate = picked);
//                               }
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           _buildModernDropdown(
//                             label: 'Type d\'abonnement',
//                             value: subscriptionTypes.contains(subscriptionType) ? subscriptionType : subscriptionTypes[0],
//                             items: subscriptionTypes,
//                             onChanged: (value) {
//                               if (value != null && mounted) {
//                                 setStateDialog(() {
//                                   subscriptionType = value;
//                                   endDate = _calculateEndDate(startDate, value);
//                                 });
//                               }
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           _buildGroupSelector(selectedGroupIds, (values) {
//                             if (mounted) {
//                               setStateDialog(() => selectedGroupIds = values.toSet());
//                             }
//                           }),
//                         ],
//                       ),
//                     ),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[50],
//                         borderRadius: const BorderRadius.only(
//                           bottomLeft: Radius.circular(16),
//                           bottomRight: Radius.circular(16),
//                         ),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           _buildActionButton(
//                             label: 'Annuler',
//                             onPressed: () => Navigator.pop(context),
//                             isSecondary: true,
//                           ),
//                           const SizedBox(width: 8),
//                           _buildActionButton(
//                             label: 'Enregistrer',
//                             onPressed: () async {
//                               if (startDate == null || endDate == null || subscriptionType.isEmpty || selectedGroupIds.isEmpty) {
//                                 _showModernSnackBar('Veuillez remplir tous les champs', isError: true);
//                                 return;
//                               }
//                               final updatedSubscription = {
//                                 'startDate': Timestamp.fromDate(startDate),
//                                 'endDate': Timestamp.fromDate(endDate!),
//                                 'subscriptionType': subscriptionType,
//                                 'groupIds': selectedGroupIds.toList(),
//                                 'mois': DateFormat('MMMM', 'fr_FR').format(startDate),
//                               };
//                               try {
//                                 await DbService().updateSubscription(widget.adherentId, subscriptionId, updatedSubscription);
//                                 if (mounted) {
//                                   Navigator.pop(context);
//                                   _loadData();
//                                   _showModernSnackBar('Abonnement mis à jour avec succès!');
//                                 }
//                               } catch (e) {
//                                 _showModernSnackBar('Erreur lors de la mise à jour: $e', isError: true);
//                               }
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Future<void> _deleteSubscription(String subscriptionId) async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: AppColors.lightBackgroundColor,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: AppColors.errorColor.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(Icons.warning_amber, color: AppColors.errorColor, size: 24),
//             ),
//             const SizedBox(width: 12),
//             Text(
//               'Attention !',
//               style: GoogleFonts.poppins(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textColor,
//               ),
//             ),
//           ],
//         ),
//         content: Text(
//           'Cette action supprimera définitivement l\'abonnement et toutes les séances associées. Êtes-vous sûr de vouloir continuer ?',
//           style: GoogleFonts.poppins(
//             fontSize: 14,
//             color: AppColors.secondaryTextColor,
//             height: 1.4,
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: Text(
//               'Annuler',
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.secondaryTextColor,
//               ),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.errorColor,
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//             ),
//             child: Text(
//               'Supprimer',
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );

//     if (confirm == true) {
//       try {
//         setState(() => _isLoading = true);
//         await DbService().deleteSubscription(widget.adherentId, subscriptionId);
//         _showModernSnackBar('Abonnement supprimé avec succès');
//         await _loadData();
//       } catch (e) {
//         _showModernSnackBar('Erreur lors de la suppression: $e', isError: true);
//       } finally {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   Widget _buildDatePickerTheme(Widget child) {
//     return Theme(
//       data: ThemeData.light().copyWith(
//         colorScheme: ColorScheme.light(
//           primary: AppColors.accentColor,
//           onPrimary: Colors.white,
//           surface: Colors.white,
//         ),
//         dialogBackgroundColor: Colors.white,
//       ),
//       child: child,
//     );
//   }

//   Widget _buildModernTextField({
//     required String label,
//     required String value,
//     required IconData icon,
//     bool readOnly = false,
//     VoidCallback? onTap,
//     TextInputType? keyboardType,
//     TextEditingController? controller,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: TextField(
//         controller: controller ?? TextEditingController(text: value),
//         readOnly: readOnly,
//         onTap: onTap,
//         keyboardType: keyboardType,
//         style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
//         decoration: InputDecoration(
//           labelText: label,
//           labelStyle: GoogleFonts.poppins(
//             fontSize: 12,
//             color: Colors.grey[600],
//             fontWeight: FontWeight.w500,
//           ),
//           prefixIcon: Container(
//             margin: const EdgeInsets.all(8),
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, color: AppColors.accentColor, size: 18),
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
//         ),
//       ),
//     );
//   }

//   Widget _buildModernDropdown({
//     required String label,
//     required String value,
//     required List<String> items,
//     required ValueChanged<String?> onChanged,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: DropdownButtonFormField<String>(
//         value: value,
//         decoration: InputDecoration(
//           labelText: label,
//           labelStyle: GoogleFonts.poppins(
//             fontSize: 12,
//             color: Colors.grey[600],
//             fontWeight: FontWeight.w500,
//           ),
//           prefixIcon: Container(
//             margin: const EdgeInsets.all(8),
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(Icons.subscriptions, color: AppColors.accentColor, size: 18),
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
//         ),
//         items: items.map((type) => DropdownMenuItem<String>(
//           value: type,
//           child: Text(
//             type,
//             style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
//           ),
//         )).toList(),
//         onChanged: onChanged,
//         dropdownColor: Colors.white,
//         elevation: 6,
//         iconEnabledColor: AppColors.accentColor,
//       ),
//     );
//   }

//   Widget _buildGroupSelector(Set<String> selectedGroupIds, ValueChanged<List<String>> onChanged) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Groupes',
//           style: GoogleFonts.poppins(
//             fontSize: 12,
//             fontWeight: FontWeight.w600,
//             color: Colors.grey[700],
//           ),
//         ),
//         const SizedBox(height: 6),
//         Container(
//           decoration: BoxDecoration(
//             color: Colors.grey[50],
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: Colors.grey[200]!),
//           ),
//           child: MultiSelectDialogField<String>(
//             items: _groups.map((g) => MultiSelectItem<String>(g['id'] as String, g['nom'] as String)).toList(),
//             initialValue: selectedGroupIds.toList(),
//             title: Text('Sélectionnez les groupes', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
//             buttonText: Text(
//               selectedGroupIds.isEmpty ? 'Sélectionnez les groupes' : '${selectedGroupIds.length} groupe(s) sélectionné(s)',
//               style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
//             ),
//             buttonIcon: Icon(Icons.group, color: AppColors.accentColor, size: 18),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: Colors.transparent),
//             ),
//             chipDisplay: MultiSelectChipDisplay(
//               textStyle: GoogleFonts.poppins(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w500),
//               chipColor: AppColors.accentColor,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//             ),
//             onConfirm: onChanged,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildActionButton({
//     required String label,
//     required VoidCallback onPressed,
//     bool isSecondary = false,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//         boxShadow: isSecondary ? null : [
//           BoxShadow(
//             color: AppColors.accentColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: isSecondary ? Colors.grey[200] : AppColors.accentColor,
//           foregroundColor: isSecondary ? Colors.grey[700] : Colors.white,
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//           elevation: isSecondary ? 0 : 3,
//         ),
//         child: Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontSize: 12,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }

//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null || subscriptionType.isEmpty) return null;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 9 mois': 9,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _navigateToEditAdherent() async {
//     final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//     final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//     final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//     final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//     final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//     await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           elevation: 12,
//           child: Container(
//             constraints: const BoxConstraints(maxWidth: 450),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(16),
//               color: Colors.white,
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [AppColors.accentColor, AppColors.accentColor.withOpacity(0.9)],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: const BorderRadius.only(
//                       topLeft: Radius.circular(16),
//                       topRight: Radius.circular(16),
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(6),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: const Icon(Icons.person, color: Colors.white, size: 20),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Text(
//                           'Modifier le profil',
//                           style: GoogleFonts.poppins(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     children: [
//                       _buildModernTextField(
//                         label: 'Nom',
//                         value: '',
//                         icon: Icons.person,
//                         controller: nomController,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Prénom',
//                         value: '',
//                         icon: Icons.person_outline,
//                         controller: prenomController,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Matricule',
//                         value: '',
//                         icon: Icons.confirmation_number,
//                         controller: matriculeController,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Téléphone',
//                         value: '',
//                         icon: Icons.phone,
//                         controller: telephoneController,
//                         keyboardType: TextInputType.phone,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Email',
//                         value: '',
//                         icon: Icons.email,
//                         controller: emailController,
//                         keyboardType: TextInputType.emailAddress,
//                       ),
//                     ],
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[50],
//                     borderRadius: const BorderRadius.only(
//                       bottomLeft: Radius.circular(16),
//                       bottomRight: Radius.circular(16),
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       _buildActionButton(
//                         label: 'Annuler',
//                         onPressed: () => Navigator.pop(context),
//                         isSecondary: true,
//                       ),
//                       const SizedBox(width: 8),
//                       _buildActionButton(
//                         label: 'Enregistrer',
//                         onPressed: () async {
//                           if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                             _showModernSnackBar('Les champs Nom, Prénom et Email sont obligatoires', isError: true);
//                             return;
//                           }
//                           final updatedAdherent = {
//                             'nom': nomController.text.trim(),
//                             'prenom': prenomController.text.trim(),
//                             'matricule': matriculeController.text.trim(),
//                             'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                             'email': emailController.text.trim(),
//                           };
//                           try {
//                             await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                             if (mounted) {
//                               Navigator.pop(context);
//                               _loadData();
//                               _showModernSnackBar('Profil mis à jour avec succès!');
//                             }
//                           } catch (e) {
//                             _showModernSnackBar('Erreur lors de la mise à jour: $e', isError: true);
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildInfoSection() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isMobile = constraints.maxWidth < 400;
//         final dynamicPadding = isMobile ? 12.0 : 16.0;
//         final iconSize = isMobile ? 16.0 : 18.0;
//         final fontSizeTitle = isMobile ? 14.0 : 16.0;
//         final fontSizeLabel = isMobile ? 10.0 : 11.0;
//         final fontSizeValue = isMobile ? 12.0 : 13.0;
//         final rowSpacing = isMobile ? 6.0 : 8.0;
//         final iconMargin = isMobile ? 8.0 : 12.0;

//         return SlideTransition(
//           position: _slideAnimation,
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: Container(
//               padding: EdgeInsets.all(dynamicPadding),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Container(
//                         padding: EdgeInsets.all(isMobile ? 8.0 : 10.0),
//                         decoration: BoxDecoration(
//                           color: AppColors.accentColor,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Icon(Icons.person, color: Colors.white, size: iconSize),
//                       ),
//                       SizedBox(width: isMobile ? 8.0 : 12.0),
//                       Expanded(
//                         child: Text(
//                           'Informations Personnelles',
//                           style: GoogleFonts.poppins(
//                             fontSize: fontSizeTitle,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.grey[800],
//                           ),
//                         ),
//                       ),
//                       if (!isMobile)
//                         Container(
//                           decoration: BoxDecoration(
//                             color: AppColors.accentColor.withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               IconButton(
//                                 icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 18),
//                                 onPressed: _isLoading ? null : _navigateToEditAdherent,
//                                 tooltip: 'Modifier le profil',
//                               ),
//                               IconButton(
//                                 icon: const Icon(Icons.add, color: AppColors.accentColor, size: 18),
//                                 onPressed: _isLoading
//                                     ? null
//                                     : () => Navigator.push(
//                                           context,
//                                           MaterialPageRoute(
//                                             builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                                           ),
//                                         ).then((_) => _loadData()),
//                                 tooltip: 'Ajouter un abonnement',
//                               ),
//                             ],
//                           ),
//                         )
//                       else
//                         PopupMenuButton(
//                           icon: Icon(Icons.more_vert, color: AppColors.accentColor, size: 18),
//                           onSelected: (value) {
//                             if (value == 'edit') {
//                               _navigateToEditAdherent();
//                             } else if (value == 'add') {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                                 ),
//                               ).then((_) => _loadData());
//                             }
//                           },
//                           itemBuilder: (context) => [
//                             PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 16), SizedBox(width: 8), Text('Modifier')])),
//                             PopupMenuItem(value: 'add', child: Row(children: [Icon(Icons.add, size: 16), SizedBox(width: 8), Text('Ajouter abonnement')])),
//                           ],
//                         ),
//                     ],
//                   ),
//                   SizedBox(height: isMobile ? 8.0 : 12.0),
//                   _buildModernInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//                       ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//                       : 'Non spécifiée', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildModernInfoRow(IconData icon, String label, String value, double iconSize, double fontSizeLabel, double fontSizeValue, double iconMargin) {
//     return Container(
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, color: AppColors.accentColor, size: iconSize),
//           ),
//           SizedBox(width: iconMargin),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: GoogleFonts.poppins(
//                     fontSize: fontSizeLabel,
//                     color: Colors.grey[600],
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value,
//                   style: GoogleFonts.poppins(
//                     fontSize: fontSizeValue,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.grey[800],
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isMobile = constraints.maxWidth < 400;
//         final dynamicPadding = isMobile ? 12.0 : 16.0;
//         final iconSize = isMobile ? 24.0 : 26.0;
//         final fontSizeLabel = isMobile ? 10.0 : 11.0;
//         final fontSizeValue = isMobile ? 16.0 : 18.0;

//         final isActive = _hasActiveSubscription();
//         return SlideTransition(
//           position: _slideAnimation,
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: Container(
//               padding: EdgeInsets.all(dynamicPadding),
//               decoration: BoxDecoration(
//                 color: isActive ? Colors.green[50] : Colors.red[50],
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: (isActive ? Colors.green : Colors.red).withOpacity(0.15),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: isActive ? Colors.green[400] : Colors.red[400],
//                       borderRadius: BorderRadius.circular(16),
//                       boxShadow: [
//                         BoxShadow(
//                           color: (isActive ? Colors.green : Colors.red).withOpacity(0.2),
//                           blurRadius: 6,
//                           offset: const Offset(0, 3),
//                         ),
//                       ],
//                     ),
//                     child: Icon(
//                       isActive ? Icons.check_circle : Icons.cancel,
//                       color: Colors.white,
//                       size: iconSize,
//                     ),
//                   ),
//                   SizedBox(width: isMobile ? 12.0 : 16.0),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Statut de l\'abonnement',
//                           style: GoogleFonts.poppins(
//                             fontSize: fontSizeLabel,
//                             color: Colors.grey[600],
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         const SizedBox(height: 2),
//                         Text(
//                           isActive ? 'ACTIF' : 'EXPIRÉ',
//                           style: GoogleFonts.poppins(
//                             fontSize: fontSizeValue,
//                             fontWeight: FontWeight.bold,
//                             color: isActive ? Colors.green[700] : Colors.red[700],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isMobile = constraints.maxWidth < 400;
//         final dynamicPadding = isMobile ? 12.0 : 16.0;
//         final iconSize = isMobile ? 16.0 : 18.0;
//         final fontSizeTitle = isMobile ? 14.0 : 16.0;
//         final fontSizeLabel = isMobile ? 10.0 : 11.0;
//         final fontSizeValue = isMobile ? 12.0 : 13.0;

//         if (_subscriptionHistory.isEmpty) {
//           return SlideTransition(
//             position: _slideAnimation,
//             child: FadeTransition(
//               opacity: _fadeAnimation,
//               child: Container(
//                 padding: EdgeInsets.all(dynamicPadding),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.05),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[100],
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: Icon(
//                         Icons.history,
//                         color: Colors.grey[400],
//                         size: isMobile ? 32.0 : 36.0,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Aucun historique',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeTitle,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                     Text(
//                       'Aucune subscription n\'a été trouvée',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeLabel,
//                         color: Colors.grey[500],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }

//         final validHistory = _subscriptionHistory.where((entry) {
//           return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
//         }).toList();

//         if (validHistory.isEmpty) {
//           return SlideTransition(
//             position: _slideAnimation,
//             child: FadeTransition(
//               opacity: _fadeAnimation,
//               child: Container(
//                 padding: EdgeInsets.all(dynamicPadding),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.05),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.orange[100],
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: Icon(
//                         Icons.warning,
//                         color: Colors.orange[400],
//                         size: isMobile ? 32.0 : 36.0,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Données invalides',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeTitle,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                     Text(
//                       'Aucune subscription valide trouvée',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeLabel,
//                         color: Colors.grey[500],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }

//         validHistory.sort((a, b) {
//           final dateA = (a['endDate'] is Timestamp) ? (a['endDate'] as Timestamp).toDate() : DateTime.tryParse(a['endDate'].toString()) ?? DateTime.now();
//           final dateB = (b['endDate'] is Timestamp) ? (b['endDate'] as Timestamp).toDate() : DateTime.tryParse(b['endDate'].toString()) ?? DateTime.now();
//           return dateB.compareTo(dateA);
//         });

//         return SlideTransition(
//           position: _slideAnimation,
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: Container(
//               padding: EdgeInsets.all(dynamicPadding),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           color: AppColors.accentColor,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: const Icon(Icons.history, color: Colors.white, size: 20),
//                       ),
//                       SizedBox(width: isMobile ? 8.0 : 12.0),
//                       Text(
//                         'Historique des Abonnements',
//                         style: GoogleFonts.poppins(
//                           fontSize: fontSizeTitle,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.grey[800],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   ListView.builder(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: validHistory.length,
//                     itemBuilder: (context, index) {
//                       final entry = validHistory[index];
//                       final startDate = (entry['startDate'] is Timestamp)
//                           ? (entry['startDate'] as Timestamp).toDate()
//                           : DateTime.tryParse(entry['startDate'].toString()) ?? DateTime.now();
//                       final endDate = (entry['endDate'] is Timestamp)
//                           ? (entry['endDate'] as Timestamp).toDate()
//                           : DateTime.tryParse(entry['endDate'].toString()) ?? DateTime.now();
//                       final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
//                       final groupNames = groupIds.isNotEmpty
//                           ? groupIds.map((groupId) {
//                               final group = _groups.firstWhere((g) => g['id'] == groupId, orElse: () => {'nom': 'Groupe supprimé'});
//                               return group['nom'] as String;
//                             }).toList()
//                           : ['Aucun groupe assigné'];
//                       final isActive = _isSubscriptionActive(entry);

//                       return Container(
//                         margin: const EdgeInsets.only(bottom: 12),
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                             color: isActive ? Colors.green[200]! : Colors.grey[200]!,
//                             width: 1,
//                           ),
//                           boxShadow: [
//                             BoxShadow(
//                               color: isActive ? Colors.green.withOpacity(0.1) : Colors.black.withOpacity(0.05),
//                               blurRadius: 6,
//                               offset: const Offset(0, 3),
//                             ),
//                           ],
//                         ),
//                         child: Padding(
//                           padding: const EdgeInsets.all(12),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 children: [
//                                   Container(
//                                     padding: const EdgeInsets.all(6),
//                                     decoration: BoxDecoration(
//                                       color: isActive ? Colors.green[100] : Colors.grey[100],
//                                       borderRadius: BorderRadius.circular(8),
//                                     ),
//                                     child: Icon(
//                                       isActive ? Icons.check_circle : Icons.access_time,
//                                       color: isActive ? Colors.green[600] : Colors.grey[600],
//                                       size: iconSize,
//                                     ),
//                                   ),
//                                   const SizedBox(width: 8),
//                                   Expanded(
//                                     child: Column(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         Text(
//                                           entry['subscriptionType'] ?? 'Non spécifié',
//                                           style: GoogleFonts.poppins(
//                                             fontSize: fontSizeValue,
//                                             fontWeight: FontWeight.bold,
//                                             color: Colors.grey[800],
//                                           ),
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                         Text(
//                                           'Du ${DateFormat('dd/MM/yyyy').format(startDate.toLocal())} au ${DateFormat('dd/MM/yyyy').format(endDate.toLocal())}',
//                                           style: GoogleFonts.poppins(
//                                             fontSize: fontSizeLabel,
//                                             color: Colors.grey[600],
//                                           ),
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                   Container(
//                                     padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                                     decoration: BoxDecoration(
//                                       color: isActive ? Colors.green[100] : Colors.red[100],
//                                       borderRadius: BorderRadius.circular(16),
//                                     ),
//                                     child: Text(
//                                       isActive ? 'ACTIF' : 'EXPIRÉ',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: 10,
//                                         fontWeight: FontWeight.bold,
//                                         color: isActive ? Colors.green[700] : Colors.red[700],
//                                       ),
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                               if (groupNames.isNotEmpty) ...[
//                                 const SizedBox(height: 8),
//                                 Wrap(
//                                   spacing: 6,
//                                   runSpacing: 4,
//                                   children: groupNames.map((groupName) => Container(
//                                     padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
//                                     decoration: BoxDecoration(
//                                       color: AppColors.accentColor.withOpacity(0.1),
//                                       borderRadius: BorderRadius.circular(10),
//                                       border: Border.all(color: AppColors.accentColor.withOpacity(0.3)),
//                                     ),
//                                     child: Text(
//                                       groupName,
//                                       style: GoogleFonts.poppins(
//                                         fontSize: 10,
//                                         fontWeight: FontWeight.w500,
//                                         color: AppColors.accentColor,
//                                       ),
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   )).toList(),
//                                 ),
//                               ],
//                               const SizedBox(height: 8),
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.end,
//                                 children: [
//                                   if (!isMobile)
//                                     Row(
//                                       children: [
//                                         Container(
//                                           decoration: BoxDecoration(
//                                             color: Colors.grey[100],
//                                             borderRadius: BorderRadius.circular(8),
//                                           ),
//                                           child: IconButton(
//                                             icon: Icon(Icons.edit, color: AppColors.accentColor, size: 16),
//                                             onPressed: _isLoading ? null : () => _editSubscription(entry),
//                                             tooltip: 'Modifier l\'abonnement',
//                                             splashRadius: 18,
//                                           ),
//                                         ),
//                                         const SizedBox(width: 6),
//                                         Container(
//                                           decoration: BoxDecoration(
//                                             color: Colors.grey[100],
//                                             borderRadius: BorderRadius.circular(8),
//                                           ),
//                                           child: IconButton(
//                                             icon: Icon(Icons.description, color: AppColors.accentColor, size: 16),
//                                             onPressed: _isLoading
//                                                 ? null
//                                                 : () => Navigator.push(
//                                                       context,
//                                                       MaterialPageRoute(
//                                                         builder: (context) => SeanceTrackingPage(
//                                                           adherentId: widget.adherentId,
//                                                           subscriptionId: entry['id'],
//                                                           subscriptionData: entry,
//                                                         ),
//                                                       ),
//                                                     ).then((_) => _loadData()),
//                                             tooltip: 'Voir la fiche technique',
//                                             splashRadius: 18,
//                                           ),
//                                         ),
//                                         const SizedBox(width: 6),
//                                         Container(
//                                           decoration: BoxDecoration(
//                                             color: Colors.grey[100],
//                                             borderRadius: BorderRadius.circular(8),
//                                           ),
//                                           child: IconButton(
//                                             icon: Icon(Icons.delete, color: Colors.red[600], size: 16),
//                                             onPressed: _isLoading ? null : () => _deleteSubscription(entry['id']),
//                                             tooltip: 'Supprimer l\'abonnement',
//                                             splashRadius: 18,
//                                           ),
//                                         ),
//                                       ],
//                                     )
//                                   else
//                                     PopupMenuButton(
//                                       icon: Icon(Icons.more_vert, color: AppColors.accentColor, size: 18),
//                                       onSelected: (value) {
//                                         if (value == 'edit') {
//                                           _editSubscription(entry);
//                                         } else if (value == 'view') {
//                                           Navigator.push(
//                                             context,
//                                             MaterialPageRoute(
//                                               builder: (context) => SeanceTrackingPage(
//                                                 adherentId: widget.adherentId,
//                                                 subscriptionId: entry['id'],
//                                                 subscriptionData: entry,
//                                               ),
//                                             ),
//                                           ).then((_) => _loadData());
//                                         } else if (value == 'delete') {
//                                           _deleteSubscription(entry['id']);
//                                         }
//                                       },
//                                       itemBuilder: (context) => [
//                                         PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 16), SizedBox(width: 8), Text('Modifier')])),
//                                         PopupMenuItem(value: 'view', child: Row(children: [Icon(Icons.description, size: 16), SizedBox(width: 8), Text('Fiche technique')])),
//                                         PopupMenuItem(value: 'delete', child: Row(children: [Icon(Icons.delete, size: 16, color: Colors.red[600]), SizedBox(width: 8), Text('Supprimer')])),
//                                       ],
//                                     ),
//                                 ],
//                               ),
//                             ],
//                           ),
//                         ),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       body: CustomScrollView(
//         slivers: [
//           SliverAppBar(
//             expandedHeight: 100,
//             floating: false,
//             pinned: true,
//             elevation: 0,
//             backgroundColor: Colors.transparent,
//             flexibleSpace: FlexibleSpaceBar(
//               background: Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       AppColors.accentColor,
//                       AppColors.accentColor.withOpacity(0.9),
//                     ],
//                   ),
//                 ),
//                 child: SafeArea(
//                   child: Padding(
//                     padding: const EdgeInsets.all(16),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         Text(
//                           'Profil Adhérent',
//                           style: GoogleFonts.poppins(
//                             fontSize: 12,
//                             color: Colors.white.withOpacity(0.9),
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           '${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//                           style: GoogleFonts.poppins(
//                             fontSize: 18,
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             leading: Container(
//               margin: const EdgeInsets.all(6),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: IconButton(
//                 icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
//                 onPressed: () => Navigator.pop(context),
//               ),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: _isLoading
//                 ? Container(
//                     height: MediaQuery.of(context).size.height * 0.5,
//                     child: Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(16),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.05),
//                                   blurRadius: 10,
//                                   offset: const Offset(0, 4),
//                                 ),
//                               ],
//                             ),
//                             child: CircularProgressIndicator(
//                               color: AppColors.accentColor,
//                               strokeWidth: 2,
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           Text(
//                             'Chargement des données...',
//                             style: GoogleFonts.poppins(
//                               fontSize: 12,
//                               color: Colors.grey[600],
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   )
//                 : RefreshIndicator(
//                     onRefresh: _loadData,
//                     color: AppColors.accentColor,
//                     backgroundColor: Colors.white,
//                     child: Padding(
//                       padding: const EdgeInsets.all(12.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _buildInfoSection(),
//                           const SizedBox(height: 12),
//                           _buildSubscriptionStatusSection(),
//                           const SizedBox(height: 12),
//                           _buildSubscriptionHistorySection(),
//                           const SizedBox(height: 20),
//                         ],
//                       ),
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }





// import 'package:aqa_app/Add_Subscription_Page.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/Seances_Traking_Page.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:multi_select_flutter/multi_select_flutter.dart';

// class AdherentProfilePage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AdherentProfilePage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AdherentProfilePageState createState() => _AdherentProfilePageState();
// }

// class _AdherentProfilePageState extends State<AdherentProfilePage> with TickerProviderStateMixin {
//   bool _isLoading = true;
//   late Map<String, dynamic> _adherentData;
//   List<Map<String, dynamic>> _subscriptionHistory = [];
//   List<Map<String, dynamic>> _groups = [
//     {'id': 'couche', 'nom': 'Couché'},
//     {'id': 'decouche', 'nom': 'Découché'},
//   ];

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _adherentData = Map<String, dynamic>.from(widget.adherent);

//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );

//     _fadeAnimation = Tween<double>(
//       begin: 0.0,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeInOut,
//     ));

//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.2),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeOutCubic,
//     ));

//     _loadData();
//     _loadGroups();
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? _groups;
//       if (mounted) {
//         setState(() {
//           _groups = groups.isNotEmpty ? groups : _groups;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         _showModernSnackBar('Erreur lors du chargement des groupes: $e', isError: true);
//       }
//     }
//   }

//   Future<void> _loadData() async {
//     try {
//       final dbService = DbService();
//       final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? _adherentData;
//       final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
//       if (mounted) {
//         setState(() {
//           _adherentData = updatedAdherent;
//           _subscriptionHistory = subscriptions;
//           _isLoading = false;
//         });
//         _animationController.forward();
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => _isLoading = false);
//         _showModernSnackBar('Erreur lors du chargement des données: $e', isError: true);
//       }
//     }
//   }

//   void _showModernSnackBar(String message, {bool isError = false}) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             Icon(
//               isError ? Icons.error_outline : Icons.check_circle_outline,
//               color: Colors.white,
//               size: 18,
//             ),
//             const SizedBox(width: 8),
//             Expanded(
//               child: Text(
//                 message,
//                 style: GoogleFonts.poppins(
//                   fontSize: 12,
//                   color: Colors.white,
//                   fontWeight: FontWeight.w500,
//                 ),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: isError ? Colors.red[600] : Colors.green[600],
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         margin: const EdgeInsets.all(12),
//         duration: const Duration(seconds: 3),
//         elevation: 6,
//       ),
//     );
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> subscription) {
//     final now = DateTime.now();
//     final startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate']?.toString() ?? '') ?? now;
//     final endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate']?.toString() ?? '') ?? now;
//     return endDate.isAfter(now) && startDate.isBefore(now);
//   }

//   bool _hasActiveSubscription() {
//     return _subscriptionHistory.isNotEmpty && _subscriptionHistory.any(_isSubscriptionActive);
//   }

//   Future<void> _editSubscription(Map<String, dynamic> subscription) async {
//     final subscriptionId = subscription['id'] as String?;
//     if (subscriptionId == null) {
//       _showModernSnackBar('Erreur: ID de l\'abonnement manquant', isError: true);
//       return;
//     }

//     var startDate = subscription['startDate'] is Timestamp
//         ? (subscription['startDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['startDate']?.toString() ?? '') ?? DateTime.now();
//     DateTime? endDate = subscription['endDate'] is Timestamp
//         ? (subscription['endDate'] as Timestamp).toDate()
//         : DateTime.tryParse(subscription['endDate']?.toString() ?? '') ?? DateTime.now();
//     String subscriptionType = subscription['subscriptionType']?.toString() ?? 'Starter 1 mois';
//     var selectedGroupIds = (subscription['groupIds'] as List<dynamic>?)?.cast<String>()?.toSet() ?? {};

//     const subscriptionTypes = ['Starter 1 mois', 'Silver 3 mois', 'Gold 6 mois', 'Diamond 9 mois'];

//     await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return StatefulBuilder(
//           builder: (context, setStateDialog) {
//             return Dialog(
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//               elevation: 12,
//               child: Container(
//                 constraints: const BoxConstraints(maxWidth: 450),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(16),
//                   color: Colors.white,
//                 ),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [AppColors.accentColor, AppColors.accentColor.withOpacity(0.9)],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: const BorderRadius.only(
//                           topLeft: Radius.circular(16),
//                           topRight: Radius.circular(16),
//                         ),
//                       ),
//                       child: Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(6),
//                             decoration: BoxDecoration(
//                               color: Colors.white.withOpacity(0.2),
//                               borderRadius: BorderRadius.circular(10),
//                             ),
//                             child: const Icon(Icons.edit, color: Colors.white, size: 20),
//                           ),
//                           const SizedBox(width: 12),
//                           Expanded(
//                             child: Text(
//                               'Modifier l\'abonnement',
//                               style: GoogleFonts.poppins(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                                 color: Colors.white,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Padding(
//                       padding: const EdgeInsets.all(16),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _buildModernTextField(
//                             label: 'Date de début',
//                             value: DateFormat('dd/MM/yyyy').format(startDate),
//                             icon: Icons.calendar_today,
//                             readOnly: true,
//                             onTap: () async {
//                               final picked = await showDatePicker(
//                                 context: context,
//                                 initialDate: startDate,
//                                 firstDate: DateTime(2025),
//                                 lastDate: DateTime(2030),
//                                 builder: (context, child) => _buildDatePickerTheme(child!),
//                               );
//                               if (picked != null && mounted) {
//                                 setStateDialog(() {
//                                   startDate = picked;
//                                   endDate = _calculateEndDate(picked, subscriptionType);
//                                 });
//                               }
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           _buildModernTextField(
//                             label: 'Date de fin',
//                             value: DateFormat('dd/MM/yyyy').format(endDate!),
//                             icon: Icons.calendar_today,
//                             readOnly: true,
//                             onTap: () async {
//                               final picked = await showDatePicker(
//                                 context: context,
//                                 initialDate: endDate,
//                                 firstDate: DateTime(2025),
//                                 lastDate: DateTime(2030),
//                                 builder: (context, child) => _buildDatePickerTheme(child!),
//                               );
//                               if (picked != null && mounted) {
//                                 setStateDialog(() => endDate = picked);
//                               }
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           _buildModernDropdown(
//                             label: 'Type d\'abonnement',
//                             value: subscriptionTypes.contains(subscriptionType) ? subscriptionType : subscriptionTypes[0],
//                             items: subscriptionTypes,
//                             onChanged: (value) {
//                               if (value != null && mounted) {
//                                 setStateDialog(() {
//                                   subscriptionType = value;
//                                   endDate = _calculateEndDate(startDate, value);
//                                 });
//                               }
//                             },
//                           ),
//                           const SizedBox(height: 12),
//                           _buildGroupSelector(selectedGroupIds, (values) {
//                             if (mounted) {
//                               setStateDialog(() => selectedGroupIds = values.toSet());
//                             }
//                           }),
//                         ],
//                       ),
//                     ),
//                     Container(
//                       padding: const EdgeInsets.all(16),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[50],
//                         borderRadius: const BorderRadius.only(
//                           bottomLeft: Radius.circular(16),
//                           bottomRight: Radius.circular(16),
//                         ),
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           _buildActionButton(
//                             label: 'Annuler',
//                             onPressed: () => Navigator.pop(context),
//                             isSecondary: true,
//                           ),
//                           const SizedBox(width: 8),
//                           _buildActionButton(
//                             label: 'Enregistrer',
//                             onPressed: () async {
//                               if (startDate == null || endDate == null || subscriptionType.isEmpty || selectedGroupIds.isEmpty) {
//                                 _showModernSnackBar('Veuillez remplir tous les champs', isError: true);
//                                 return;
//                               }
//                               final updatedSubscription = {
//                                 'startDate': Timestamp.fromDate(startDate),
//                                 'endDate': Timestamp.fromDate(endDate!),
//                                 'subscriptionType': subscriptionType,
//                                 'groupIds': selectedGroupIds.toList(),
//                                 'mois': DateFormat('MMMM', 'fr_FR').format(startDate),
//                               };
//                               try {
//                                 await DbService().updateSubscription(widget.adherentId, subscriptionId, updatedSubscription);
//                                 if (mounted) {
//                                   Navigator.pop(context);
//                                   _loadData();
//                                   _showModernSnackBar('Abonnement mis à jour avec succès!');
//                                 }
//                               } catch (e) {
//                                 _showModernSnackBar('Erreur lors de la mise à jour: $e', isError: true);
//                               }
//                             },
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Future<void> _deleteSubscription(String subscriptionId) async {
//     final confirm = await showDialog<bool>(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: AppColors.lightBackgroundColor,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         title: Row(
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 color: AppColors.errorColor.withOpacity(0.1),
//                 borderRadius: BorderRadius.circular(8),
//               ),
//               child: Icon(Icons.warning_amber, color: AppColors.errorColor, size: 24),
//             ),
//             const SizedBox(width: 12),
//             Text(
//               'Attention !',
//               style: GoogleFonts.poppins(
//                 fontSize: 18,
//                 fontWeight: FontWeight.w700,
//                 color: AppColors.textColor,
//               ),
//             ),
//           ],
//         ),
//         content: Text(
//           'Cette action supprimera définitivement l\'abonnement et toutes les séances associées. Êtes-vous sûr de vouloir continuer ?',
//           style: GoogleFonts.poppins(
//             fontSize: 14,
//             color: AppColors.secondaryTextColor,
//             height: 1.4,
//           ),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context, false),
//             child: Text(
//               'Annuler',
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.secondaryTextColor,
//               ),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () => Navigator.pop(context, true),
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.errorColor,
//               foregroundColor: Colors.white,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//             ),
//             child: Text(
//               'Supprimer',
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );

//     if (confirm == true) {
//       try {
//         setState(() => _isLoading = true);
//         await DbService().deleteSubscription(widget.adherentId, subscriptionId);
//         _showModernSnackBar('Abonnement supprimé avec succès');
//         await _loadData();
//       } catch (e) {
//         _showModernSnackBar('Erreur lors de la suppression: $e', isError: true);
//       } finally {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   Widget _buildDatePickerTheme(Widget child) {
//     return Theme(
//       data: ThemeData.light().copyWith(
//         colorScheme: ColorScheme.light(
//           primary: AppColors.accentColor,
//           onPrimary: Colors.white,
//           surface: Colors.white,
//         ),
//         dialogBackgroundColor: Colors.white,
//       ),
//       child: child,
//     );
//   }

//   Widget _buildModernTextField({
//     required String label,
//     required String value,
//     required IconData icon,
//     bool readOnly = false,
//     VoidCallback? onTap,
//     TextInputType? keyboardType,
//     TextEditingController? controller,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: TextField(
//         controller: controller ?? TextEditingController(text: value),
//         readOnly: readOnly,
//         onTap: onTap,
//         keyboardType: keyboardType,
//         style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
//         decoration: InputDecoration(
//           labelText: label,
//           labelStyle: GoogleFonts.poppins(
//             fontSize: 12,
//             color: Colors.grey[600],
//             fontWeight: FontWeight.w500,
//           ),
//           prefixIcon: Container(
//             margin: const EdgeInsets.all(8),
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, color: AppColors.accentColor, size: 18),
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
//         ),
//       ),
//     );
//   }

//   Widget _buildModernDropdown({
//     required String label,
//     required String value,
//     required List<String> items,
//     required ValueChanged<String?> onChanged,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: DropdownButtonFormField<String>(
//         value: value,
//         decoration: InputDecoration(
//           labelText: label,
//           labelStyle: GoogleFonts.poppins(
//             fontSize: 12,
//             color: Colors.grey[600],
//             fontWeight: FontWeight.w500,
//           ),
//           prefixIcon: Container(
//             margin: const EdgeInsets.all(8),
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(Icons.subscriptions, color: AppColors.accentColor, size: 18),
//           ),
//           border: OutlineInputBorder(
//             borderRadius: BorderRadius.circular(12),
//             borderSide: BorderSide.none,
//           ),
//           contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
//         ),
//         items: items.map((type) => DropdownMenuItem<String>(
//           value: type,
//           child: Text(
//             type,
//             style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
//           ),
//         )).toList(),
//         onChanged: onChanged,
//         dropdownColor: Colors.white,
//         elevation: 6,
//         iconEnabledColor: AppColors.accentColor,
//       ),
//     );
//   }

//   Widget _buildGroupSelector(Set<String> selectedGroupIds, ValueChanged<List<String>> onChanged) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           'Groupes',
//           style: GoogleFonts.poppins(
//             fontSize: 12,
//             fontWeight: FontWeight.w600,
//             color: Colors.grey[700],
//           ),
//         ),
//         const SizedBox(height: 6),
//         Container(
//           decoration: BoxDecoration(
//             color: Colors.grey[50],
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: Colors.grey[200]!),
//           ),
//           child: MultiSelectDialogField<String>(
//             items: _groups.map((g) => MultiSelectItem<String>(g['id'] as String, g['nom'] as String)).toList(),
//             initialValue: selectedGroupIds.toList(),
//             title: Text('Sélectionnez les groupes', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
//             buttonText: Text(
//               selectedGroupIds.isEmpty ? 'Sélectionnez les groupes' : '${selectedGroupIds.length} groupe(s) sélectionné(s)',
//               style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
//             ),
//             buttonIcon: Icon(Icons.group, color: AppColors.accentColor, size: 18),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(color: Colors.transparent),
//             ),
//             chipDisplay: MultiSelectChipDisplay(
//               textStyle: GoogleFonts.poppins(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w500),
//               chipColor: AppColors.accentColor,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//             ),
//             onConfirm: onChanged,
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildActionButton({
//     required String label,
//     required VoidCallback onPressed,
//     bool isSecondary = false,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(10),
//         boxShadow: isSecondary ? null : [
//           BoxShadow(
//             color: AppColors.accentColor.withOpacity(0.2),
//             blurRadius: 6,
//             offset: const Offset(0, 3),
//           ),
//         ],
//       ),
//       child: ElevatedButton(
//         onPressed: onPressed,
//         style: ElevatedButton.styleFrom(
//           backgroundColor: isSecondary ? Colors.grey[200] : AppColors.accentColor,
//           foregroundColor: isSecondary ? Colors.grey[700] : Colors.white,
//           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//           elevation: isSecondary ? 0 : 3,
//         ),
//         child: Text(
//           label,
//           style: GoogleFonts.poppins(
//             fontSize: 12,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ),
//     );
//   }

//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null || subscriptionType.isEmpty) return null;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 9 mois': 9,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _navigateToEditAdherent() async {
//     final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
//     final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
//     final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
//     final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
//     final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

//     await showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder: (context) {
//         return Dialog(
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           elevation: 12,
//           child: Container(
//             constraints: const BoxConstraints(maxWidth: 450),
//             decoration: BoxDecoration(
//               borderRadius: BorderRadius.circular(16),
//               color: Colors.white,
//             ),
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     gradient: LinearGradient(
//                       colors: [AppColors.accentColor, AppColors.accentColor.withOpacity(0.9)],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     ),
//                     borderRadius: const BorderRadius.only(
//                       topLeft: Radius.circular(16),
//                       topRight: Radius.circular(16),
//                     ),
//                   ),
//                   child: Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(6),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(10),
//                         ),
//                         child: const Icon(Icons.person, color: Colors.white, size: 20),
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(
//                         child: Text(
//                           'Modifier le profil',
//                           style: GoogleFonts.poppins(
//                             fontSize: 16,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.white,
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     children: [
//                       _buildModernTextField(
//                         label: 'Nom',
//                         value: '',
//                         icon: Icons.person,
//                         controller: nomController,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Prénom',
//                         value: '',
//                         icon: Icons.person_outline,
//                         controller: prenomController,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Matricule',
//                         value: '',
//                         icon: Icons.confirmation_number,
//                         controller: matriculeController,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Téléphone',
//                         value: '',
//                         icon: Icons.phone,
//                         controller: telephoneController,
//                         keyboardType: TextInputType.phone,
//                       ),
//                       const SizedBox(height: 12),
//                       _buildModernTextField(
//                         label: 'Email',
//                         value: '',
//                         icon: Icons.email,
//                         controller: emailController,
//                         keyboardType: TextInputType.emailAddress,
//                       ),
//                     ],
//                   ),
//                 ),
//                 Container(
//                   padding: const EdgeInsets.all(16),
//                   decoration: BoxDecoration(
//                     color: Colors.grey[50],
//                     borderRadius: const BorderRadius.only(
//                       bottomLeft: Radius.circular(16),
//                       bottomRight: Radius.circular(16),
//                     ),
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.end,
//                     children: [
//                       _buildActionButton(
//                         label: 'Annuler',
//                         onPressed: () => Navigator.pop(context),
//                         isSecondary: true,
//                       ),
//                       const SizedBox(width: 8),
//                       _buildActionButton(
//                         label: 'Enregistrer',
//                         onPressed: () async {
//                           if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
//                             _showModernSnackBar('Les champs Nom, Prénom et Email sont obligatoires', isError: true);
//                             return;
//                           }
//                           final updatedAdherent = {
//                             'nom': nomController.text.trim(),
//                             'prenom': prenomController.text.trim(),
//                             'matricule': matriculeController.text.trim(),
//                             'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
//                             'email': emailController.text.trim(),
//                           };
//                           try {
//                             await DbService().updateAdherent(widget.adherentId, updatedAdherent);
//                             if (mounted) {
//                               Navigator.pop(context);
//                               _loadData();
//                               _showModernSnackBar('Profil mis à jour avec succès!');
//                             }
//                           } catch (e) {
//                             _showModernSnackBar('Erreur lors de la mise à jour: $e', isError: true);
//                           }
//                         },
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildInfoSection() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isMobile = constraints.maxWidth < 400;
//         final dynamicPadding = isMobile ? 12.0 : 16.0;
//         final iconSize = isMobile ? 16.0 : 18.0;
//         final fontSizeTitle = isMobile ? 14.0 : 16.0;
//         final fontSizeLabel = isMobile ? 10.0 : 11.0;
//         final fontSizeValue = isMobile ? 12.0 : 13.0;
//         final rowSpacing = isMobile ? 6.0 : 8.0;
//         final iconMargin = isMobile ? 8.0 : 12.0;

//         return SlideTransition(
//           position: _slideAnimation,
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: Container(
//               padding: EdgeInsets.all(dynamicPadding),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Container(
//                         padding: EdgeInsets.all(isMobile ? 8.0 : 10.0),
//                         decoration: BoxDecoration(
//                           color: AppColors.accentColor,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Icon(Icons.person, color: Colors.white, size: iconSize),
//                       ),
//                       SizedBox(width: isMobile ? 8.0 : 12.0),
//                       Expanded(
//                         child: Text(
//                           'Informations Personnelles',
//                           style: GoogleFonts.poppins(
//                             fontSize: fontSizeTitle,
//                             fontWeight: FontWeight.bold,
//                             color: Colors.grey[800],
//                           ),
//                         ),
//                       ),
//                       if (!isMobile)
//                         Container(
//                           decoration: BoxDecoration(
//                             color: AppColors.accentColor.withOpacity(0.1),
//                             borderRadius: BorderRadius.circular(10),
//                           ),
//                           child: Row(
//                             mainAxisSize: MainAxisSize.min,
//                             children: [
//                               IconButton(
//                                 icon: const Icon(Icons.edit, color: AppColors.accentColor, size: 18),
//                                 onPressed: _isLoading ? null : _navigateToEditAdherent,
//                                 tooltip: 'Modifier le profil',
//                               ),
//                               IconButton(
//                                 icon: const Icon(Icons.add, color: AppColors.accentColor, size: 18),
//                                 onPressed: _isLoading
//                                     ? null
//                                     : () => Navigator.push(
//                                           context,
//                                           MaterialPageRoute(
//                                             builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                                           ),
//                                         ).then((_) => _loadData()),
//                                 tooltip: 'Ajouter un abonnement',
//                               ),
//                             ],
//                           ),
//                         )
//                       else
//                         PopupMenuButton(
//                           icon: Icon(Icons.more_vert, color: AppColors.accentColor, size: 18),
//                           onSelected: (value) {
//                             if (value == 'edit') {
//                               _navigateToEditAdherent();
//                             } else if (value == 'add') {
//                               Navigator.push(
//                                 context,
//                                 MaterialPageRoute(
//                                   builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
//                                 ),
//                               ).then((_) => _loadData());
//                             }
//                           },
//                           itemBuilder: (context) => [
//                             PopupMenuItem(value: 'edit', child: Row(children: [Icon(Icons.edit, size: 16), SizedBox(width: 8), Text('Modifier')])),
//                             PopupMenuItem(value: 'add', child: Row(children: [Icon(Icons.add, size: 16), SizedBox(width: 8), Text('Ajouter abonnement')])),
//                           ],
//                         ),
//                     ],
//                   ),
//                   SizedBox(height: isMobile ? 8.0 : 12.0),
//                   _buildModernInfoRow(Icons.person, 'Nom', _adherentData['nom'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.person_outline, 'Prénom', _adherentData['prenom'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.confirmation_number, 'Matricule', _adherentData['matricule'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.phone, 'Téléphone', _adherentData['telephone'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.email, 'Email', _adherentData['email'] ?? 'Non spécifié', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                   SizedBox(height: rowSpacing),
//                   _buildModernInfoRow(Icons.calendar_today, 'Date d\'inscription', _adherentData['timestamp'] != null
//                       ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
//                       : 'Non spécifiée', iconSize, fontSizeLabel, fontSizeValue, iconMargin),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildModernInfoRow(IconData icon, String label, String value, double iconSize, double fontSizeLabel, double fontSizeValue, double iconMargin) {
//     return Container(
//       padding: const EdgeInsets.all(10),
//       decoration: BoxDecoration(
//         color: Colors.grey[50],
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey[200]!),
//       ),
//       child: Row(
//         children: [
//           Container(
//             padding: EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: Icon(icon, color: AppColors.accentColor, size: iconSize),
//           ),
//           SizedBox(width: iconMargin),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   label,
//                   style: GoogleFonts.poppins(
//                     fontSize: fontSizeLabel,
//                     color: Colors.grey[600],
//                     fontWeight: FontWeight.w500,
//                   ),
//                 ),
//                 const SizedBox(height: 2),
//                 Text(
//                   value,
//                   style: GoogleFonts.poppins(
//                     fontSize: fontSizeValue,
//                     fontWeight: FontWeight.w600,
//                     color: Colors.grey[800],
//                   ),
//                   maxLines: 1,
//                   overflow: TextOverflow.ellipsis,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSubscriptionStatusSection() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isMobile = constraints.maxWidth < 400;
//         final dynamicPadding = isMobile ? 12.0 : 16.0;
//         final iconSize = isMobile ? 24.0 : 26.0;
//         final fontSizeLabel = isMobile ? 10.0 : 11.0;
//         final fontSizeValue = isMobile ? 16.0 : 18.0;

//         final isActive = _hasActiveSubscription();
//         return SlideTransition(
//           position: _slideAnimation,
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: Container(
//               padding: EdgeInsets.all(dynamicPadding),
//               decoration: BoxDecoration(
//                 color: isActive ? Colors.green[50] : Colors.red[50],
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: (isActive ? Colors.green : Colors.red).withOpacity(0.15),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(12),
//                     decoration: BoxDecoration(
//                       color: isActive ? Colors.green[400] : Colors.red[400],
//                       borderRadius: BorderRadius.circular(16),
//                       boxShadow: [
//                         BoxShadow(
//                           color: (isActive ? Colors.green : Colors.red).withOpacity(0.2),
//                           blurRadius: 6,
//                           offset: const Offset(0, 3),
//                         ),
//                       ],
//                     ),
//                     child: Icon(
//                       isActive ? Icons.check_circle : Icons.cancel,
//                       color: Colors.white,
//                       size: iconSize,
//                     ),
//                   ),
//                   SizedBox(width: isMobile ? 12.0 : 16.0),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Statut de l\'abonnement',
//                           style: GoogleFonts.poppins(
//                             fontSize: fontSizeLabel,
//                             color: Colors.grey[600],
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         const SizedBox(height: 2),
//                         Text(
//                           isActive ? 'ACTIF' : 'EXPIRÉ',
//                           style: GoogleFonts.poppins(
//                             fontSize: fontSizeValue,
//                             fontWeight: FontWeight.bold,
//                             color: isActive ? Colors.green[700] : Colors.red[700],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildSubscriptionHistorySection() {
//     return LayoutBuilder(
//       builder: (context, constraints) {
//         final isMobile = constraints.maxWidth < 400;
//         final dynamicPadding = isMobile ? 12.0 : 16.0;
//         final iconSize = isMobile ? 14.0 : 16.0; // Réduit pour mobile
//         final fontSizeTitle = isMobile ? 14.0 : 16.0;
//         final fontSizeLabel = isMobile ? 10.0 : 11.0;
//         final fontSizeValue = isMobile ? 12.0 : 13.0;

//         if (_subscriptionHistory.isEmpty) {
//           return SlideTransition(
//             position: _slideAnimation,
//             child: FadeTransition(
//               opacity: _fadeAnimation,
//               child: Container(
//                 padding: EdgeInsets.all(dynamicPadding),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.05),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.grey[100],
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: Icon(
//                         Icons.history,
//                         color: Colors.grey[400],
//                         size: isMobile ? 32.0 : 36.0,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Aucun historique',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeTitle,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                     Text(
//                       'Aucune subscription n\'a été trouvée',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeLabel,
//                         color: Colors.grey[500],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }

//         final validHistory = _subscriptionHistory.where((entry) {
//           return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
//         }).toList();

//         if (validHistory.isEmpty) {
//           return SlideTransition(
//             position: _slideAnimation,
//             child: FadeTransition(
//               opacity: _fadeAnimation,
//               child: Container(
//                 padding: EdgeInsets.all(dynamicPadding),
//                 decoration: BoxDecoration(
//                   color: Colors.white,
//                   borderRadius: BorderRadius.circular(16),
//                   boxShadow: [
//                     BoxShadow(
//                       color: Colors.black.withOpacity(0.05),
//                       blurRadius: 10,
//                       offset: const Offset(0, 4),
//                     ),
//                   ],
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.orange[100],
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: Icon(
//                         Icons.warning,
//                         color: Colors.orange[400],
//                         size: isMobile ? 32.0 : 36.0,
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'Données invalides',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeTitle,
//                         fontWeight: FontWeight.w600,
//                         color: Colors.grey[600],
//                       ),
//                     ),
//                     Text(
//                       'Aucune subscription valide trouvée',
//                       style: GoogleFonts.poppins(
//                         fontSize: fontSizeLabel,
//                         color: Colors.grey[500],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           );
//         }

//         validHistory.sort((a, b) {
//           final dateA = (a['endDate'] is Timestamp) ? (a['endDate'] as Timestamp).toDate() : DateTime.tryParse(a['endDate'].toString()) ?? DateTime.now();
//           final dateB = (b['endDate'] is Timestamp) ? (b['endDate'] as Timestamp).toDate() : DateTime.tryParse(b['endDate'].toString()) ?? DateTime.now();
//           return dateB.compareTo(dateA);
//         });

//         return SlideTransition(
//           position: _slideAnimation,
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: Container(
//               padding: EdgeInsets.all(dynamicPadding),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(16),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 10,
//                     offset: const Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(10),
//                         decoration: BoxDecoration(
//                           color: AppColors.accentColor,
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: const Icon(Icons.history, color: Colors.white, size: 20),
//                       ),
//                       SizedBox(width: isMobile ? 8.0 : 12.0),
//                       Text(
//                         'Historique des Abonnements',
//                         style: GoogleFonts.poppins(
//                           fontSize: fontSizeTitle,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.grey[800],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 12),
//                   ListView.builder(
//                     shrinkWrap: true,
//                     physics: const NeverScrollableScrollPhysics(),
//                     itemCount: validHistory.length,
//                     itemBuilder: (context, index) {
//                       final entry = validHistory[index];
//                       final startDate = (entry['startDate'] is Timestamp)
//                           ? (entry['startDate'] as Timestamp).toDate()
//                           : DateTime.tryParse(entry['startDate'].toString()) ?? DateTime.now();
//                       final endDate = (entry['endDate'] is Timestamp)
//                           ? (entry['endDate'] as Timestamp).toDate()
//                           : DateTime.tryParse(entry['endDate'].toString()) ?? DateTime.now();
//                       final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
//                       final groupNames = groupIds.isNotEmpty
//                           ? groupIds.map((groupId) {
//                               final group = _groups.firstWhere((g) => g['id'] == groupId, orElse: () => {'nom': 'Groupe supprimé'});
//                               return group['nom'] as String;
//                             }).toList()
//                           : ['Aucun groupe assigné'];
//                       final isActive = _isSubscriptionActive(entry);

//                       return Container(
//                         margin: const EdgeInsets.only(bottom: 12),
//                         padding: EdgeInsets.all(isMobile ? 8.0 : 12.0), // Réduit pour mobile
//                         decoration: BoxDecoration(
//                           color: Colors.white,
//                           borderRadius: BorderRadius.circular(12),
//                           border: Border.all(
//                             color: isActive ? Colors.green[200]! : Colors.grey[200]!,
//                             width: 1,
//                           ),
//                           boxShadow: [
//                             BoxShadow(
//                               color: isActive ? Colors.green.withOpacity(0.1) : Colors.black.withOpacity(0.05),
//                               blurRadius: 6,
//                               offset: const Offset(0, 3),
//                             ),
//                           ],
//                         ),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Row(
//                               children: [
//                                 Container(
//                                   padding: const EdgeInsets.all(6),
//                                   decoration: BoxDecoration(
//                                     color: isActive ? Colors.green[100] : Colors.grey[100],
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: Icon(
//                                     isActive ? Icons.check_circle : Icons.access_time,
//                                     color: isActive ? Colors.green[600] : Colors.grey[600],
//                                     size: iconSize,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   child: Column(
//                                     crossAxisAlignment: CrossAxisAlignment.start,
//                                     children: [
//                                       Text(
//                                         entry['subscriptionType'] ?? 'Non spécifié',
//                                         style: GoogleFonts.poppins(
//                                           fontSize: fontSizeValue,
//                                           fontWeight: FontWeight.bold,
//                                           color: Colors.grey[800],
//                                         ),
//                                         maxLines: 1,
//                                         overflow: TextOverflow.ellipsis,
//                                       ),
//                                       Text(
//                                         'Du ${DateFormat('dd/MM/yyyy').format(startDate.toLocal())} au ${DateFormat('dd/MM/yyyy').format(endDate.toLocal())}',
//                                         style: GoogleFonts.poppins(
//                                           fontSize: fontSizeLabel,
//                                           color: Colors.grey[600],
//                                         ),
//                                         maxLines: 1,
//                                         overflow: TextOverflow.ellipsis,
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                                 Container(
//                                   padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
//                                   decoration: BoxDecoration(
//                                     color: isActive ? Colors.green[100] : Colors.red[100],
//                                     borderRadius: BorderRadius.circular(16),
//                                   ),
//                                   child: Text(
//                                     isActive ? 'ACTIF' : 'EXPIRÉ',
//                                     style: GoogleFonts.poppins(
//                                       fontSize: 10,
//                                       fontWeight: FontWeight.bold,
//                                       color: isActive ? Colors.green[700] : Colors.red[700],
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             if (groupNames.isNotEmpty) ...[
//                               const SizedBox(height: 8),
//                               Wrap(
//                                 spacing: 6,
//                                 runSpacing: 4,
//                                 children: groupNames.map((groupName) => Container(
//                                   padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
//                                   decoration: BoxDecoration(
//                                     color: AppColors.accentColor.withOpacity(0.1),
//                                     borderRadius: BorderRadius.circular(10),
//                                     border: Border.all(color: AppColors.accentColor.withOpacity(0.3)),
//                                   ),
//                                   child: Text(
//                                     groupName,
//                                     style: GoogleFonts.poppins(
//                                       fontSize: 10,
//                                       fontWeight: FontWeight.w500,
//                                       color: AppColors.accentColor,
//                                     ),
//                                     maxLines: 1,
//                                     overflow: TextOverflow.ellipsis,
//                                   ),
//                                 )).toList(),
//                               ),
//                             ],
//                             const SizedBox(height: 8),
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.end,
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 Container(
//                                   decoration: BoxDecoration(
//                                     color: Colors.grey[100],
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: IconButton(
//                                     icon: Icon(Icons.edit, color: AppColors.accentColor, size: iconSize),
//                                     onPressed: _isLoading ? null : () => _editSubscription(entry),
//                                     tooltip: 'Modifier l\'abonnement',
//                                     splashRadius: isMobile ? 16 : 18,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 6),
//                                 Container(
//                                   decoration: BoxDecoration(
//                                     color: Colors.grey[100],
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: IconButton(
//                                     icon: Icon(Icons.description, color: AppColors.accentColor, size: iconSize),
//                                     onPressed: _isLoading
//                                         ? null
//                                         : () => Navigator.push(
//                                               context,
//                                               MaterialPageRoute(
//                                                 builder: (context) => SeanceTrackingPage(
//                                                   adherentId: widget.adherentId,
//                                                   subscriptionId: entry['id'],
//                                                   subscriptionData: entry,
//                                                 ),
//                                               ),
//                                             ).then((_) => _loadData()),
//                                     tooltip: 'Voir la fiche technique',
//                                     splashRadius: isMobile ? 16 : 18,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 6),
//                                 Container(
//                                   decoration: BoxDecoration(
//                                     color: Colors.grey[100],
//                                     borderRadius: BorderRadius.circular(8),
//                                   ),
//                                   child: IconButton(
//                                     icon: Icon(Icons.delete, color: Colors.red[600], size: iconSize),
//                                     onPressed: _isLoading ? null : () => _deleteSubscription(entry['id']),
//                                     tooltip: 'Supprimer l\'abonnement',
//                                     splashRadius: isMobile ? 16 : 18,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       );
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.grey[100],
//       body: CustomScrollView(
//         slivers: [
//           SliverAppBar(
//             expandedHeight: 100,
//             floating: false,
//             pinned: true,
//             elevation: 0,
//             backgroundColor: Colors.transparent,
//             flexibleSpace: FlexibleSpaceBar(
//               background: Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       AppColors.accentColor,
//                       AppColors.accentColor.withOpacity(0.9),
//                     ],
//                   ),
//                 ),
//                 child: SafeArea(
//                   child: Padding(
//                     padding: const EdgeInsets.all(16),
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         Text(
//                           'Profil Adhérent',
//                           style: GoogleFonts.poppins(
//                             fontSize: 12,
//                             color: Colors.white.withOpacity(0.9),
//                             fontWeight: FontWeight.w500,
//                           ),
//                         ),
//                         const SizedBox(height: 4),
//                         Text(
//                           '${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
//                           style: GoogleFonts.poppins(
//                             fontSize: 18,
//                             color: Colors.white,
//                             fontWeight: FontWeight.bold,
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             leading: Container(
//               margin: const EdgeInsets.all(6),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: IconButton(
//                 icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
//                 onPressed: () => Navigator.pop(context),
//               ),
//             ),
//           ),
//           SliverToBoxAdapter(
//             child: _isLoading
//                 ? Container(
//                     height: MediaQuery.of(context).size.height * 0.5,
//                     child: Center(
//                       child: Column(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(16),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(16),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: Colors.black.withOpacity(0.05),
//                                   blurRadius: 10,
//                                   offset: const Offset(0, 4),
//                                 ),
//                               ],
//                             ),
//                             child: CircularProgressIndicator(
//                               color: AppColors.accentColor,
//                               strokeWidth: 2,
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           Text(
//                             'Chargement des données...',
//                             style: GoogleFonts.poppins(
//                               fontSize: 12,
//                               color: Colors.grey[600],
//                               fontWeight: FontWeight.w500,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   )
//                 : RefreshIndicator(
//                     onRefresh: _loadData,
//                     color: AppColors.accentColor,
//                     backgroundColor: Colors.white,
//                     child: Padding(
//                       padding: const EdgeInsets.all(12.0),
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           _buildInfoSection(),
//                           const SizedBox(height: 12),
//                           _buildSubscriptionStatusSection(),
//                           const SizedBox(height: 12),
//                           _buildSubscriptionHistorySection(),
//                           const SizedBox(height: 20),
//                         ],
//                       ),
//                     ),
//                   ),
//           ),
//         ],
//       ),
//     );
//   }
// }


import 'package:aqa_app/Add_Subscription_Page.dart';
import 'package:aqa_app/App_Colors.dart';
import 'package:aqa_app/Database_Service.dart';
import 'package:aqa_app/Seances_Traking_Page.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';

class AdherentProfilePage extends StatefulWidget {
  final String adherentId;
  final Map<String, dynamic> adherent;

  const AdherentProfilePage({required this.adherentId, required this.adherent, super.key});

  @override
  _AdherentProfilePageState createState() => _AdherentProfilePageState();
}

class _AdherentProfilePageState extends State<AdherentProfilePage> with TickerProviderStateMixin {
  bool _isLoading = true;
  bool _isError = false;
  late Map<String, dynamic> _adherentData;
  List<Map<String, dynamic>> _subscriptionHistory = [];
  List<Map<String, dynamic>> _groups = [
    {'id': 'couche', 'nom': 'Couché'},
    {'id': 'decouche', 'nom': 'Découché'},
  ];

  late AnimationController _animationController;
  late AnimationController _staggerController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  late List<Animation<Offset>> _staggeredAnimations;

  @override
  void initState() {
    super.initState();
    _adherentData = Map<String, dynamic>.from(widget.adherent);

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _staggerController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: const Interval(0.2, 1.0, curve: Curves.easeOutBack),
      ),
    );

    _staggeredAnimations = List.generate(3, (index) {
      return Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
        CurvedAnimation(
          parent: _staggerController,
          curve: Interval(index * 0.2, 0.6 + (index * 0.2), curve: Curves.easeOutBack),
        ),
      );
    });

    _loadData();
    _loadGroups();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _staggerController.dispose();
    super.dispose();
  }

  Future<void> _loadGroups() async {
    try {
      final groups = await DbService().getAllGroupes() ?? _groups;
      if (mounted) {
        setState(() => _groups = groups.isNotEmpty ? groups : _groups);
      }
    } catch (e) {
      if (mounted) {
        _showModernSnackBar('Erreur lors du chargement des groupes: $e', isError: true);
      }
    }
  }

  Future<void> _loadData() async {
    try {
      final dbService = DbService();
      final updatedAdherent = await dbService.getAdherentById(widget.adherentId) ?? _adherentData;
      final subscriptions = await dbService.getSubscriptionsByAdherentId(widget.adherentId) ?? [];
      if (mounted) {
        setState(() {
          _adherentData = updatedAdherent;
          _subscriptionHistory = subscriptions;
          _isLoading = false;
          _isError = false;
        });
        _animationController.forward();
        _staggerController.forward();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _isError = true;
        });
        _showModernSnackBar('Erreur lors du chargement des données: $e', isError: true);
      }
    }
  }

  void _showModernSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                isError ? Icons.error_outline_rounded : Icons.check_circle_outline_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: isError ? Colors.red[600] : Colors.green[600],
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        elevation: 8,
      ),
    );
  }

  bool _isSubscriptionActive(Map<String, dynamic> subscription) {
    final now = DateTime.now();
    final startDate = subscription['startDate'] is Timestamp
        ? (subscription['startDate'] as Timestamp).toDate()
        : DateTime.tryParse(subscription['startDate']?.toString() ?? '') ?? now;
    final endDate = subscription['endDate'] is Timestamp
        ? (subscription['endDate'] as Timestamp).toDate()
        : DateTime.tryParse(subscription['endDate']?.toString() ?? '') ?? now;
    return endDate.isAfter(now) && startDate.isBefore(now);
  }

  bool _hasActiveSubscription() {
    return _subscriptionHistory.any(_isSubscriptionActive);
  }

  Future<void> _editSubscription(Map<String, dynamic> subscription) async {
    final subscriptionId = subscription['id'] as String?;
    if (subscriptionId == null) {
      _showModernSnackBar('Erreur: ID de l\'abonnement manquant', isError: true);
      return;
    }

    var startDate = subscription['startDate'] is Timestamp
        ? (subscription['startDate'] as Timestamp).toDate()
        : DateTime.tryParse(subscription['startDate']?.toString() ?? '') ?? DateTime.now();
    var endDate = subscription['endDate'] is Timestamp
        ? (subscription['endDate'] as Timestamp).toDate()
        : DateTime.tryParse(subscription['endDate']?.toString() ?? '') ?? DateTime.now();
    var subscriptionType = subscription['subscriptionType']?.toString() ?? 'Starter 1 mois';
    var selectedGroupIds = (subscription['groupIds'] as List<dynamic>?)?.cast<String>()?.toSet() ?? {};

    const subscriptionTypes = ['Starter 1 mois', 'Silver 3 mois', 'Gold 6 mois', 'Diamond 9 mois'];

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setStateDialog) => Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 12,
          child: Container(
            constraints: BoxConstraints(
              maxWidth: MediaQuery.of(context).size.width * 0.9,
              maxHeight: MediaQuery.of(context).size.height * 0.8,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildDialogHeader('Modifier l\'abonnement', Icons.edit_rounded),
                Flexible(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildModernTextField(
                          label: 'Date de début',
                          value: DateFormat('dd/MM/yyyy').format(startDate),
                          icon: Icons.calendar_today_rounded,
                          readOnly: true,
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: startDate,
                              firstDate: DateTime(2025),
                              lastDate: DateTime(2030),
                              builder: (context, child) => _buildDatePickerTheme(child!),
                            );
                            if (picked != null && mounted) {
                              setStateDialog(() {
                                startDate = picked;
                                endDate = _calculateEndDate(picked, subscriptionType)!;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildModernTextField(
                          label: 'Date de fin',
                          value: DateFormat('dd/MM/yyyy').format(endDate),
                          icon: Icons.event_rounded,
                          readOnly: true,
                          onTap: () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: endDate,
                              firstDate: DateTime(2025),
                              lastDate: DateTime(2030),
                              builder: (context, child) => _buildDatePickerTheme(child!),
                            );
                            if (picked != null && mounted) {
                              setStateDialog(() => endDate = picked);
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildModernDropdown(
                          label: 'Type d\'abonnement',
                          value: subscriptionTypes.contains(subscriptionType) ? subscriptionType : subscriptionTypes[0],
                          items: subscriptionTypes,
                          onChanged: (value) {
                            if (value != null && mounted) {
                              setStateDialog(() {
                                subscriptionType = value;
                                endDate = _calculateEndDate(startDate, value)!;
                              });
                            }
                          },
                        ),
                        const SizedBox(height: 12),
                        _buildGroupSelector(selectedGroupIds, (values) {
                          if (mounted) {
                            setStateDialog(() => selectedGroupIds = values.toSet());
                          }
                        }),
                      ],
                    ),
                  ),
                ),
                _buildDialogFooter(
                  onCancel: () => Navigator.pop(context),
                  onSave: () async {
                    if (startDate == null || endDate == null || subscriptionType.isEmpty || selectedGroupIds.isEmpty) {
                      _showModernSnackBar('Veuillez remplir tous les champs', isError: true);
                      return;
                    }
                    final updatedSubscription = {
                      'startDate': Timestamp.fromDate(startDate),
                      'endDate': Timestamp.fromDate(endDate),
                      'subscriptionType': subscriptionType,
                      'groupIds': selectedGroupIds.toList(),
                      'mois': DateFormat('MMMM', 'fr_FR').format(startDate),
                    };
                    try {
                      await DbService().updateSubscription(widget.adherentId, subscriptionId, updatedSubscription);
                      if (mounted) {
                        Navigator.pop(context);
                        _loadData();
                        _showModernSnackBar('Abonnement mis à jour avec succès!');
                      }
                    } catch (e) {
                      _showModernSnackBar('Erreur lors de la mise à jour: $e', isError: true);
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _deleteSubscription(String subscriptionId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(Icons.warning_amber_rounded, color: Colors.red[600], size: 24),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                'Confirmer la suppression',
                style: GoogleFonts.poppins(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: Colors.grey[800],
                ),
              ),
            ),
          ],
        ),
        content: Text(
          'Voulez-vous vraiment supprimer cet abonnement et toutes les séances associées ?',
          style: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
            height: 1.5,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            ),
            child: Text(
              'Annuler',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: Colors.grey[600],
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 2,
            ),
            child: Text(
              'Supprimer',
              style: GoogleFonts.poppins(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        setState(() => _isLoading = true);
        await DbService().deleteSubscription(widget.adherentId, subscriptionId);
        _showModernSnackBar('Abonnement supprimé avec succès');
        await _loadData();
      } catch (e) {
        _showModernSnackBar('Erreur lors de la suppression: $e', isError: true);
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Widget _buildDialogHeader(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.accentColor, AppColors.accentColor.withOpacity(0.9)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: Colors.white, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDialogFooter({required VoidCallback onCancel, required VoidCallback onSave}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          _buildActionButton(
            label: 'Annuler',
            onPressed: onCancel,
            isSecondary: true,
          ),
          const SizedBox(width: 8),
          _buildActionButton(
            label: 'Enregistrer',
            onPressed: onSave,
          ),
        ],
      ),
    );
  }

  Widget _buildDatePickerTheme(Widget child) {
    return Theme(
      data: ThemeData.light().copyWith(
        colorScheme: ColorScheme.light(
          primary: AppColors.accentColor,
          onPrimary: Colors.white,
          surface: Colors.white,
        ),
        dialogBackgroundColor: Colors.white,
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.accentColor,
            textStyle: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w600),
          ),
        ),
      ),
      child: child,
    );
  }

  Widget _buildModernTextField({
    required String label,
    required String value,
    required IconData icon,
    bool readOnly = false,
    VoidCallback? onTap,
    TextInputType? keyboardType,
    TextEditingController? controller,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: controller ?? TextEditingController(text: value),
        readOnly: readOnly,
        onTap: onTap,
        keyboardType: keyboardType,
        style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500, color: Colors.grey[800]),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, color: AppColors.accentColor, size: 18),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }

  Widget _buildModernDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String?> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!, width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        value: value,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: GoogleFonts.poppins(
            fontSize: 12,
            color: Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
          prefixIcon: Container(
            margin: const EdgeInsets.all(8),
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppColors.accentColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(Icons.subscriptions_rounded, color: AppColors.accentColor, size: 18),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
          filled: true,
          fillColor: Colors.white,
        ),
        items: items.map((type) => DropdownMenuItem<String>(
          value: type,
          child: Text(
            type,
            style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        )).toList(),
        onChanged: onChanged,
        dropdownColor: Colors.white,
        elevation: 8,
        iconEnabledColor: AppColors.accentColor,
      ),
    );
  }

  Widget _buildGroupSelector(Set<String> selectedGroupIds, ValueChanged<List<String>> onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Groupes',
          style: GoogleFonts.poppins(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!, width: 1),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: MultiSelectDialogField<String>(
            items: _groups.map((g) => MultiSelectItem<String>(g['id'] as String, g['nom'] as String)).toList(),
            initialValue: selectedGroupIds.toList(),
            title: Text('Sélectionnez les groupes', style: GoogleFonts.poppins(fontSize: 14, fontWeight: FontWeight.w600)),
            buttonText: Text(
              selectedGroupIds.isEmpty ? 'Sélectionnez les groupes' : '${selectedGroupIds.length} groupe(s) sélectionné(s)',
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey[600]),
            ),
            buttonIcon: Icon(Icons.group_rounded, color: AppColors.accentColor, size: 18),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.transparent),
            ),
            chipDisplay: MultiSelectChipDisplay(
              textStyle: GoogleFonts.poppins(fontSize: 10, color: Colors.white, fontWeight: FontWeight.w500),
              chipColor: AppColors.accentColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onConfirm: onChanged,
            dialogHeight: MediaQuery.of(context).size.height * 0.4,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String label,
    required VoidCallback onPressed,
    bool isSecondary = false,
  }) {
    return GestureDetector(
      onTapDown: (_) => HapticFeedback.lightImpact(),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          boxShadow: isSecondary
              ? null
              : [
                  BoxShadow(
                    color: AppColors.accentColor.withOpacity(0.2),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ],
        ),
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: isSecondary ? Colors.grey[200] : AppColors.accentColor,
            foregroundColor: isSecondary ? Colors.grey[700] : Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: isSecondary ? 0 : 4,
          ),
          child: Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
    if (startDate == null || subscriptionType == null || subscriptionType.isEmpty) return null;
    final monthsToAdd = {
      'Starter 1 mois': 1,
      'Silver 3 mois': 3,
      'Gold 6 mois': 6,
      'Diamond 9 mois': 9,
    }[subscriptionType] ?? 1;
    return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
  }

  Future<void> _navigateToEditAdherent() async {
    final TextEditingController nomController = TextEditingController(text: _adherentData['nom'] ?? '');
    final TextEditingController prenomController = TextEditingController(text: _adherentData['prenom'] ?? '');
    final TextEditingController matriculeController = TextEditingController(text: _adherentData['matricule'] ?? '');
    final TextEditingController telephoneController = TextEditingController(text: _adherentData['telephone'] ?? '');
    final TextEditingController emailController = TextEditingController(text: _adherentData['email'] ?? '');

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        elevation: 12,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.9,
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildDialogHeader('Modifier le profil', Icons.person_rounded),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _buildModernTextField(
                        label: 'Nom',
                        value: '',
                        icon: Icons.person_rounded,
                        controller: nomController,
                      ),
                      const SizedBox(height: 12),
                      _buildModernTextField(
                        label: 'Prénom',
                        value: '',
                        icon: Icons.person_outline_rounded,
                        controller: prenomController,
                      ),
                      const SizedBox(height: 12),
                      _buildModernTextField(
                        label: 'Matricule',
                        value: '',
                        icon: Icons.confirmation_number_rounded,
                        controller: matriculeController,
                      ),
                      const SizedBox(height: 12),
                      _buildModernTextField(
                        label: 'Téléphone',
                        value: '',
                        icon: Icons.phone_rounded,
                        controller: telephoneController,
                        keyboardType: TextInputType.phone,
                      ),
                      const SizedBox(height: 12),
                      _buildModernTextField(
                        label: 'Email',
                        value: '',
                        icon: Icons.email_rounded,
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ],
                  ),
                ),
              ),
              _buildDialogFooter(
                onCancel: () => Navigator.pop(context),
                onSave: () async {
                  if (nomController.text.isEmpty || prenomController.text.isEmpty || emailController.text.isEmpty) {
                    _showModernSnackBar('Les champs Nom, Prénom et Email sont obligatoires', isError: true);
                    return;
                  }
                  final updatedAdherent = {
                    'nom': nomController.text.trim(),
                    'prenom': prenomController.text.trim(),
                    'matricule': matriculeController.text.trim(),
                    'telephone': telephoneController.text.trim().isEmpty ? null : telephoneController.text.trim(),
                    'email': emailController.text.trim(),
                  };
                  try {
                    await DbService().updateAdherent(widget.adherentId, updatedAdherent);
                    if (mounted) {
                      Navigator.pop(context);
                      _loadData();
                      _showModernSnackBar('Profil mis à jour avec succès!');
                    }
                  } catch (e) {
                    _showModernSnackBar('Erreur lors de la mise à jour: $e', isError: true);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoSection() {
    return SlideTransition(
      position: _staggeredAnimations[0],
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isSmallScreen = constraints.maxWidth < 360;
            final dynamicPadding = isSmallScreen ? 12.0 : 16.0;
            final iconSize = isSmallScreen ? 16.0 : 18.0;
            return Container(
              margin: EdgeInsets.all(dynamicPadding),
              padding: EdgeInsets.all(dynamicPadding),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(isSmallScreen ? 8.0 : 10.0),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.accentColor, AppColors.accentColor.withOpacity(0.9)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.person_rounded, color: Colors.white, size: iconSize),
                      ),
                      SizedBox(width: isSmallScreen ? 8.0 : 12.0),
                      Expanded(
                        child: Text(
                          'Informations Personnelles',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors.grey[800],
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.grey[200]!),
                        ),
                        child: PopupMenuButton<String>(
                          icon: Icon(Icons.more_vert_rounded, color: AppColors.accentColor, size: 18),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          elevation: 8,
                          onSelected: (value) {
                            if (value == 'edit') {
                              _navigateToEditAdherent();
                            } else if (value == 'add') {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
                                ),
                              ).then((_) => _loadData());
                            }
                          },
                          itemBuilder: (context) => [
                            PopupMenuItem(
                              value: 'edit',
                              child: Row(
                                children: [
                                  Icon(Icons.edit_rounded, size: 16, color: AppColors.accentColor),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Modifier',
                                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                            PopupMenuItem(
                              value: 'add',
                              child: Row(
                                children: [
                                  Icon(Icons.add_rounded, size: 16, color: Colors.green[600]),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Ajouter abonnement',
                                    style: GoogleFonts.poppins(fontSize: 12, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ..._buildInfoRows(isSmallScreen, iconSize),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  List<Widget> _buildInfoRows(bool isSmallScreen, double iconSize) {
    final infoItems = [
      {'icon': Icons.person_rounded, 'label': 'Nom', 'value': _adherentData['nom'] ?? 'Non spécifié'},
      {'icon': Icons.person_outline_rounded, 'label': 'Prénom', 'value': _adherentData['prenom'] ?? 'Non spécifié'},
      {'icon': Icons.confirmation_number_rounded, 'label': 'Matricule', 'value': _adherentData['matricule'] ?? 'Non spécifié'},
      {'icon': Icons.phone_rounded, 'label': 'Téléphone', 'value': _adherentData['telephone'] ?? 'Non spécifié'},
      {'icon': Icons.email_rounded, 'label': 'Email', 'value': _adherentData['email'] ?? 'Non spécifié'},
      {
        'icon': Icons.calendar_today_rounded,
        'label': 'Date d\'inscription',
        'value': _adherentData['timestamp'] != null
            ? DateFormat('dd/MM/yyyy').format((_adherentData['timestamp'] as Timestamp).toDate())
            : 'Non spécifiée',
      },
    ];

    return infoItems.asMap().entries.map((entry) {
      final index = entry.key;
      final item = entry.value;
      return Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.grey[50],
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey[200]!, width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(item['icon'] as IconData, color: AppColors.accentColor, size: iconSize),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['label'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.grey[600],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item['value'] as String,
                      style: GoogleFonts.poppins(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  Widget _buildSubscriptionStatusSection() {
    return SlideTransition(
      position: _staggeredAnimations[1],
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isSmallScreen = constraints.maxWidth < 360;
            final dynamicPadding = isSmallScreen ? 12.0 : 16.0;
            final iconSize = isSmallScreen ? 20.0 : 24.0;
            final isActive = _hasActiveSubscription();
            return Container(
              margin: EdgeInsets.all(dynamicPadding),
              padding: EdgeInsets.all(dynamicPadding),
              decoration: BoxDecoration(
                color: isActive ? Colors.green[50] : Colors.red[50],
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: (isActive ? Colors.green : Colors.red).withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isActive
                            ? [Colors.green[400]!, Colors.green[500]!]
                            : [Colors.red[400]!, Colors.red[500]!],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isActive ? Icons.check_circle_rounded : Icons.cancel_rounded,
                      color: Colors.white,
                      size: iconSize,
                    ),
                  ),
                  SizedBox(width: isSmallScreen ? 10.0 : 12.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Statut de l\'abonnement',
                          style: GoogleFonts.poppins(
                            fontSize: 11,
                            color: Colors.grey[600],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          isActive ? 'ACTIF' : 'EXPIRÉ',
                          style: GoogleFonts.poppins(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isActive ? Colors.green[700] : Colors.red[700],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSubscriptionHistorySection() {
    return SlideTransition(
      position: _staggeredAnimations[2],
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isSmallScreen = constraints.maxWidth < 360;
            final dynamicPadding = isSmallScreen ? 12.0 : 16.0;
            final iconSize = isSmallScreen ? 14.0 : 16.0;

            if (_subscriptionHistory.isEmpty) {
              return Container(
                margin: EdgeInsets.all(dynamicPadding),
                padding: EdgeInsets.all(dynamicPadding * 1.5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.history_rounded,
                        color: Colors.grey[400],
                        size: isSmallScreen ? 32.0 : 36.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Aucun historique',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Aucune subscription n\'a été trouvée',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    _buildActionButton(
                      label: 'Ajouter un abonnement',
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => AddSubscriptionPage(adherentId: widget.adherentId, adherent: _adherentData),
                        ),
                      ).then((_) => _loadData()),
                    ),
                  ],
                ),
              );
            }

            final validHistory = _subscriptionHistory.where((entry) {
              return entry['startDate'] != null && entry['endDate'] != null && entry['subscriptionType'] != null;
            }).toList();

            if (validHistory.isEmpty) {
              return Container(
                margin: EdgeInsets.all(dynamicPadding),
                padding: EdgeInsets.all(dynamicPadding * 1.5),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.orange[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.warning_rounded,
                        color: Colors.orange[400],
                        size: isSmallScreen ? 32.0 : 36.0,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Données invalides',
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: Colors.grey[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Aucune subscription valide trouvée',
                      style: GoogleFonts.poppins(
                        fontSize: 11,
                        color: Colors.grey[500],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }

            validHistory.sort((a, b) {
              final dateA = (a['endDate'] is Timestamp)
                  ? (a['endDate'] as Timestamp).toDate()
                  : DateTime.tryParse(a['endDate'].toString()) ?? DateTime.now();
              final dateB = (b['endDate'] is Timestamp)
                  ? (b['endDate'] as Timestamp).toDate()
                  : DateTime.tryParse(b['endDate'].toString()) ?? DateTime.now();
              return dateB.compareTo(dateA);
            });

            return Container(
              margin: EdgeInsets.all(dynamicPadding),
              padding: EdgeInsets.all(dynamicPadding),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [AppColors.accentColor, AppColors.accentColor.withOpacity(0.9)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(Icons.history_rounded, color: Colors.white, size: iconSize),
                      ),
                      SizedBox(width: isSmallScreen ? 8.0 : 10.0),
                      Text(
                        'Historique des Abonnements',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: validHistory.length,
                    itemBuilder: (context, index) {
                      final entry = validHistory[index];
                      final startDate = (entry['startDate'] is Timestamp)
                          ? (entry['startDate'] as Timestamp).toDate()
                          : DateTime.tryParse(entry['startDate'].toString()) ?? DateTime.now();
                      final endDate = (entry['endDate'] is Timestamp)
                          ? (entry['endDate'] as Timestamp).toDate()
                          : DateTime.tryParse(entry['endDate'].toString()) ?? DateTime.now();
                      final groupIds = (entry['groupIds'] as List<dynamic>?)?.cast<String>() ?? [];
                      final groupNames = groupIds.isNotEmpty
                          ? groupIds
                              .map((id) => _groups.firstWhere((g) => g['id'] == id, orElse: () => {'nom': 'Groupe supprimé'})['nom'] as String)
                              .toList()
                          : ['Aucun groupe'];
                      final isActive = _isSubscriptionActive(entry);

                      return AnimatedContainer(
                        duration: Duration(milliseconds: 300 + (index * 100)),
                        curve: Curves.easeOutBack,
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: EdgeInsets.all(isSmallScreen ? 10.0 : 12.0),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isActive ? Colors.green[200]! : Colors.grey[200]!,
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: isActive ? Colors.green.withOpacity(0.1) : Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: isActive ? Colors.green[100] : Colors.grey[100],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    isActive ? Icons.check_circle_rounded : Icons.schedule_rounded,
                                    color: isActive ? Colors.green[600] : Colors.grey[600],
                                    size: iconSize,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        entry['subscriptionType'] ?? 'Non spécifié',
                                        style: GoogleFonts.poppins(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.grey[800],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                      Text(
                                        'Du ${DateFormat('dd/MM/yyyy').format(startDate.toLocal())} au ${DateFormat('dd/MM/yyyy').format(endDate.toLocal())}',
                                        style: GoogleFonts.poppins(
                                          fontSize: 11,
                                          color: Colors.grey[600],
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: isActive ? Colors.green[100] : Colors.red[100],
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  child: Text(
                                    isActive ? 'ACTIF' : 'EXPIRÉ',
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: isActive ? Colors.green[700] : Colors.red[700],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            if (groupNames.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: groupNames.map((groupName) => Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentColor.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(color: AppColors.accentColor.withOpacity(0.3)),
                                  ),
                                  child: Text(
                                    groupName,
                                    style: GoogleFonts.poppins(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: AppColors.accentColor,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                )).toList(),
                              ),
                            ],
                            const SizedBox(height: 8),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _buildIconButton(
                                  icon: Icons.edit_rounded,
                                  tooltip: 'Modifier l\'abonnement',
                                  onPressed: _isLoading ? null : () => _editSubscription(entry),
                                  color: AppColors.accentColor,
                                  size: iconSize,
                                ),
                                const SizedBox(width: 6),
                                _buildIconButton(
                                  icon: Icons.description_rounded,
                                  tooltip: 'Voir la fiche technique',
                                  onPressed: _isLoading
                                      ? null
                                      : () => Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (context) => SeanceTrackingPage(
                                                adherentId: widget.adherentId,
                                                subscriptionId: entry['id'],
                                                subscriptionData: entry, adherentData: {},
                                              ),
                                            ),
                                          ).then((_) => _loadData()),
                                  color: Colors.blue[600]!,
                                  size: iconSize,
                                ),
                                const SizedBox(width: 6),
                                _buildIconButton(
                                  icon: Icons.delete_rounded,
                                  tooltip: 'Supprimer l\'abonnement',
                                  onPressed: _isLoading ? null : () => _deleteSubscription(entry['id']),
                                  color: Colors.red[600]!,
                                  size: iconSize,
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildIconButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback? onPressed,
    required Color color,
    required double size,
  }) {
    return Tooltip(
      message: tooltip,
      child: GestureDetector(
        onTapDown: (_) => HapticFeedback.lightImpact(),
        child: Container(
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: color.withOpacity(0.3)),
          ),
          child: IconButton(
            icon: Icon(icon, color: color, size: size),
            onPressed: onPressed,
            splashRadius: 20,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverAppBar(
            expandedHeight: 120,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: Colors.transparent,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.accentColor,
                      AppColors.accentColor.withOpacity(0.85),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          'Profil Adhérent',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white.withOpacity(0.9),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Hero(
                          tag: 'adherent_name_${widget.adherentId}',
                          child: Material(
                            color: Colors.transparent,
                            child: Text(
                              '${_adherentData['nom'] ?? 'Inconnu'} ${_adherentData['prenom'] ?? 'Inconnu'}',
                              style: GoogleFonts.poppins(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            leading: Container(
              margin: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 6,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: IconButton(
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white, size: 18),
                onPressed: () {
                  HapticFeedback.lightImpact();
                  Navigator.pop(context);
                },
                splashRadius: 20,
                tooltip: 'Retour',
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _isLoading
                ? Container(
                    height: MediaQuery.of(context).size.height * 0.6,
                    padding: const EdgeInsets.all(16),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(AppColors.accentColor),
                              strokeWidth: 3,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'Chargement du profil...',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: Colors.grey[600],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                : _isError
                    ? Container(
                        height: MediaQuery.of(context).size.height * 0.6,
                        padding: const EdgeInsets.all(16),
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: Colors.red[50],
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Icon(
                                  Icons.error_outline_rounded,
                                  color: Colors.red[600],
                                  size: 36,
                                ),
                              ),
                              const SizedBox(height: 12),
                              Text(
                                'Erreur de chargement',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Impossible de charger les données. Veuillez réessayer.',
                                style: GoogleFonts.poppins(
                                  fontSize: 11,
                                  color: Colors.grey[500],
                                  height: 1.5,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              _buildActionButton(
                                label: 'Réessayer',
                                onPressed: _loadData,
                              ),
                            ],
                          ),
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        color: AppColors.accentColor,
                        backgroundColor: Colors.white,
                        displacement: 20,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final isSmallScreen = constraints.maxWidth < 360;
                            final dynamicPadding = isSmallScreen ? 12.0 : 10.0;
                            return Padding(
                              padding: EdgeInsets.all(dynamicPadding),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildInfoSection(),
                                  const SizedBox(height: 2),
                                  _buildSubscriptionStatusSection(),
                                  const SizedBox(height: 5),
                                  _buildSubscriptionHistorySection(),
                                  const SizedBox(height: 32),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
    );
  }
}
