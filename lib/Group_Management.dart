// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'dart:async';

// class GroupManagementPage extends StatefulWidget {
//   const GroupManagementPage({super.key});

//   @override
//   _GroupManagementPageState createState() => _GroupManagementPageState();
// }

// class _GroupManagementPageState extends State<GroupManagementPage> with TickerProviderStateMixin {
//   final DbService _dbService = DbService();
//   List<Map<String, dynamic>> _groupes = [];
//   List<Map<String, dynamic>> _piscines = [];
//   List<Map<String, dynamic>> _coaches = [];
//   bool _isLoading = true;
//   late AnimationController _fabAnimationController;
//   late AnimationController _listAnimationController;

//   final List<String> _jours = [
//     'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _fabAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 200),
//       vsync: this,
//     );
//     _listAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );
//     _loadData();
//   }

//   @override
//   void dispose() {
//     _fabAnimationController.dispose();
//     _listAnimationController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadData() async {
//     setState(() => _isLoading = true);
//     try {
//       _groupes = await _dbService.getAllGroupes();
//       _piscines = await _dbService.getAllPiscines();
//       _coaches = await _dbService.getAllCoaches();
//       setState(() => _isLoading = false);
//       _listAnimationController.forward();
//       _fabAnimationController.forward();
//     } catch (e) {
//       setState(() => _isLoading = false);
//       _showErrorSnackBar('Erreur lors du chargement : $e');
//     }
//   }

//   void _showErrorSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.error_outline, color: Colors.white, size: 16),
//             const SizedBox(width: 6),
//             Expanded(
//               child: Text(
//                 message,
//                 style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: AppColors.errorColor,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         margin: const EdgeInsets.all(12),
//       ),
//     );
//   }

//   void _showSuccessSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.check_circle_outline, color: Colors.white, size: 16),
//             const SizedBox(width: 6),
//             Expanded(
//               child: Text(
//                 message,
//                 style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: Colors.green,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         margin: const EdgeInsets.all(12),
//       ),
//     );
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> adherent) {
//     final subscription = adherent['subscriptions'];
//     if (subscription == null || subscription['endDate'] == null) return false;
//     final endDate = subscription['endDate'] is DateTime
//         ? subscription['endDate'] as DateTime
//         : (subscription['endDate'].toDate() as DateTime);
//     return endDate.isAfter(DateTime.now());
//   }

//   // Méthode optimisée pour charger les adhérents avec pagination
//   Future<void> _showOptimizedAdherentsDialog(Map<String, dynamic> groupe) async {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => OptimizedAdherentsDialog(
//         groupe: groupe,
//         dbService: _dbService,
//         isSubscriptionActive: _isSubscriptionActive,
//       ),
//     );
//   }

//   void _showAddEditDialog({Map<String, dynamic>? groupe}) {
//     final isEditing = groupe != null;
//     String? selectedPiscineId = groupe?['piscineId'];
//     String? selectedCoachId = groupe?['coachId'];
//     String? selectedJour = groupe?['jour'];
//     final heureController = TextEditingController(text: groupe?['heure'] ?? '');
//     final nombreController = TextEditingController(text: groupe?['nombreMax']?.toString() ?? '10');
//     final nomController = TextEditingController(text: groupe?['nom'] ?? '');
//     bool generateNom = groupe == null || groupe['nom'] == null;

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => LayoutBuilder(
//         builder: (context, constraints) {
//           final isMobile = constraints.maxWidth < 600;

//           String getGeneratedNom() {
//             final piscine = _piscines.firstWhere(
//               (p) => p['id'] == selectedPiscineId,
//               orElse: () => {'name': 'Piscine'},
//             );
//             final coach = _coaches.firstWhere(
//               (c) => c['id'] == selectedCoachId,
//               orElse: () => {'name': 'Coach'},
//             );
//             return '${piscine['name']} - ${selectedJour ?? 'Jour'} ${heureController.text} - ${coach['name']}';
//           }

//           if (generateNom) {
//             nomController.text = getGeneratedNom();
//           }

//           return StatefulBuilder(
//             builder: (BuildContext context, StateSetter setDialogState) {
//               return Container(
//                 height: MediaQuery.of(context).size.height * 0.8,
//                 decoration: BoxDecoration(
//                   color: AppColors.lightBackgroundColor,
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(16),
//                     topRight: Radius.circular(16),
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       margin: const EdgeInsets.only(top: 8),
//                       width: 32,
//                       height: 3,
//                       decoration: BoxDecoration(
//                         color: Colors.grey[300],
//                         borderRadius: BorderRadius.circular(1.5),
//                       ),
//                     ),
//                     Container(
//                       padding: EdgeInsets.all(isMobile ? 12 : 16),
//                       child: Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(6),
//                             decoration: BoxDecoration(
//                               color: AppColors.accentColor.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Icon(
//                               isEditing ? Icons.edit : Icons.groups_outlined,
//                               color: AppColors.accentColor,
//                               size: isMobile ? 20 : 22,
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   isEditing ? 'Modifier le Groupe' : 'Nouveau Groupe',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: isMobile ? 16 : 18,
//                                     fontWeight: FontWeight.w700,
//                                     color: AppColors.textColor,
//                                   ),
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 Text(
//                                   isEditing
//                                       ? 'Modifiez les détails du groupe'
//                                       : 'Créez un nouveau groupe d\'entraînement',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: isMobile ? 11 : 12,
//                                     color: AppColors.secondaryTextColor,
//                                   ),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                               ],
//                             ),
//                           ),
//                           IconButton(
//                             onPressed: () => Navigator.pop(context),
//                             icon: Icon(Icons.close, color: AppColors.secondaryTextColor, size: 20),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Expanded(
//                       child: SingleChildScrollView(
//                         padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
//                         child: Column(
//                           children: [
//                             const SizedBox(height: 8),
//                             _buildDropdownField(
//                               label: 'Piscine',
//                               hint: 'Sélectionnez une piscine',
//                               icon: Icons.pool_outlined,
//                               value: selectedPiscineId,
//                               items: _piscines.map((p) => DropdownMenuItem<String>(
//                                     value: p['id'],
//                                     child: Text(
//                                       p['name'],
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   )).toList(),
//                               onChanged: (value) {
//                                 setDialogState(() {
//                                   selectedPiscineId = value;
//                                   if (generateNom) nomController.text = getGeneratedNom();
//                                 });
//                               },
//                               isRequired: true,
//                               isMobile: isMobile,
//                             ),
//                             const SizedBox(height: 12),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: _buildDropdownField(
//                                     label: 'Jour',
//                                     hint: 'Jour',
//                                     icon: Icons.calendar_today_outlined,
//                                     value: selectedJour,
//                                     items: _jours.map((jour) => DropdownMenuItem<String>(
//                                           value: jour,
//                                           child: Text(
//                                             jour,
//                                             maxLines: 1,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         )).toList(),
//                                     onChanged: (value) {
//                                       setDialogState(() {
//                                         selectedJour = value;
//                                         if (generateNom) nomController.text = getGeneratedNom();
//                                       });
//                                     },
//                                     isRequired: true,
//                                     isMobile: isMobile,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   child: _buildFormField(
//                                     controller: heureController,
//                                     label: 'Heure',
//                                     hint: '14:30',
//                                     icon: Icons.access_time_outlined,
//                                     isRequired: true,
//                                     isMobile: isMobile,
//                                     onChanged: () {
//                                       if (generateNom) nomController.text = getGeneratedNom();
//                                     },
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   flex: 3,
//                                   child: _buildDropdownField(
//                                     label: 'Coach',
//                                     hint: 'Sélectionnez un coach',
//                                     icon: Icons.person_outline,
//                                     value: selectedCoachId,
//                                     items: _coaches.map((c) => DropdownMenuItem<String>(
//                                           value: c['id'],
//                                           child: Text(
//                                             c['name'],
//                                             maxLines: 1,
//                                             overflow: TextOverflow.ellipsis,
//                                           ),
//                                         )).toList(),
//                                     onChanged: (value) {
//                                       setDialogState(() {
//                                         selectedCoachId = value;
//                                         if (generateNom) nomController.text = getGeneratedNom();
//                                       });
//                                     },
//                                     isRequired: true,
//                                     isMobile: isMobile,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   flex: 1,
//                                   child: _buildFormField(
//                                     controller: nombreController,
//                                     label: 'Capacité ',
//                                     hint: '20',
//                                     icon: Icons.group_outlined,
//                                     keyboardType: TextInputType.number,
//                                     isRequired: true,
//                                     isMobile: isMobile,
//                                     inputFormatters: [
//                                       FilteringTextInputFormatter.digitsOnly,
//                                       LengthLimitingTextInputFormatter(2),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             _buildFormField(
//                               controller: nomController,
//                               label: 'Nom du groupe',
//                               hint: 'Nom personnalisé (optionnel)',
//                               icon: Icons.label_outline,
//                               helperText: generateNom ? 'Nom généré automatiquement' : 'Nom personnalisé',
//                               readOnly: generateNom,
//                               isMobile: isMobile,
//                             ),
//                             const SizedBox(height: 12),
//                             Container(
//                               decoration: BoxDecoration(
//                                 color: AppColors.accentColor.withOpacity(0.05),
//                                 borderRadius: BorderRadius.circular(8),
//                                 border: Border.all(color: AppColors.accentColor.withOpacity(0.1)),
//                               ),
//                               child: CheckboxListTile(
//                                 title: Text(
//                                   'Génération automatique du nom',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: isMobile ? 12 : 13,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textColor,
//                                   ),
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 subtitle: Text(
//                                   'Le nom sera créé à partir des informations du groupe',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: isMobile ? 10 : 11,
//                                     color: AppColors.secondaryTextColor,
//                                   ),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 value: generateNom,
//                                 activeColor: AppColors.accentColor,
//                                 onChanged: (value) {
//                                   setDialogState(() {
//                                     generateNom = value!;
//                                     if (generateNom) nomController.text = getGeneratedNom();
//                                   });
//                                 },
//                                 dense: true,
//                               ),
//                             ),
//                             const SizedBox(height: 24),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: OutlinedButton(
//                                     onPressed: () => Navigator.pop(context),
//                                     style: OutlinedButton.styleFrom(
//                                       side: BorderSide(color: AppColors.secondaryTextColor.withOpacity(0.3)),
//                                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                                       padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 14),
//                                     ),
//                                     child: Text(
//                                       'Annuler',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: isMobile ? 12 : 13,
//                                         fontWeight: FontWeight.w600,
//                                         color: AppColors.secondaryTextColor,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   flex: 2,
//                                   child: ElevatedButton(
//                                     onPressed: () => _handleSaveGroupe(
//                                       context,
//                                       isEditing,
//                                       groupe,
//                                       selectedPiscineId,
//                                       selectedJour,
//                                       heureController,
//                                       selectedCoachId,
//                                       nombreController,
//                                       nomController,
//                                     ),
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: AppColors.accentColor,
//                                       foregroundColor: Colors.white,
//                                       elevation: 2,
//                                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                                       padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 14),
//                                     ),
//                                     child: Row(
//                                       mainAxisAlignment: MainAxisAlignment.center,
//                                       children: [
//                                         Icon(isEditing ? Icons.update : Icons.add, size: 16),
//                                         const SizedBox(width: 6),
//                                         Text(
//                                           isEditing ? 'Mettre à jour' : 'Créer le groupe',
//                                           style: GoogleFonts.poppins(
//                                             fontSize: isMobile ? 12 : 13,
//                                             fontWeight: FontWeight.w600,
//                                           ),
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 16),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildFormField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required IconData icon,
//     TextInputType? keyboardType,
//     bool isRequired = false,
//     String? helperText,
//     bool readOnly = false,
//     VoidCallback? onChanged,
//     required bool isMobile,
//     List<TextInputFormatter>? inputFormatters,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: label,
//             style: GoogleFonts.poppins(
//               fontSize: isMobile ? 12 : 14,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textColor,
//             ),
//             children: [
//               if (isRequired)
//                 TextSpan(
//                   text: ' *',
//                   style: TextStyle(color: AppColors.errorColor),
//                 ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 6),
//         Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(10),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 6,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: TextField(
//             controller: controller,
//             keyboardType: keyboardType,
//             readOnly: readOnly,
//             inputFormatters: inputFormatters,
//             onChanged: onChanged != null ? (_) => onChanged() : null,
//             style: GoogleFonts.poppins(
//               fontSize: isMobile ? 12 : 14,
//               color: readOnly ? AppColors.secondaryTextColor : AppColors.textColor,
//             ),
//             decoration: InputDecoration(
//               hintText: hint,
//               hintStyle: GoogleFonts.poppins(
//                 fontSize: isMobile ? 12 : 14,
//                 color: AppColors.secondaryTextColor.withOpacity(0.7),
//               ),
//               prefixIcon: Icon(icon, color: AppColors.accentColor, size: 18),
//               filled: true,
//               fillColor: readOnly ? Colors.grey.withOpacity(0.1) : Colors.white,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide.none,
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide(color: AppColors.accentColor, width: 2),
//               ),
//               contentPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16, vertical: isMobile ? 12 : 14),
//             ),
//           ),
//         ),
//         if (helperText != null) ...[
//           const SizedBox(height: 4),
//           Text(
//             helperText,
//             style: GoogleFonts.poppins(
//               fontSize: isMobile ? 10 : 12,
//               color: AppColors.secondaryTextColor.withOpacity(0.8),
//             ),
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _buildDropdownField({
//     required String label,
//     required String hint,
//     required IconData icon,
//     required String? value,
//     required List<DropdownMenuItem<String>> items,
//     required ValueChanged<String?> onChanged,
//     bool isRequired = false,
//     required bool isMobile,
//   }) {
//     final bool valueExists = value != null && items.any((item) => item.value == value);
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: label,
//             style: GoogleFonts.poppins(
//               fontSize: isMobile ? 12 : 14,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textColor,
//             ),
//             children: [
//               if (isRequired)
//                 TextSpan(
//                   text: ' *',
//                   style: TextStyle(color: AppColors.errorColor),
//                 ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 6),
//         Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(10),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 6,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: DropdownButtonFormField<String>(
//             value: valueExists ? value : null,
//             hint: Text(
//               hint,
//               style: GoogleFonts.poppins(
//                 fontSize: isMobile ? 12 : 14,
//                 color: AppColors.secondaryTextColor.withOpacity(0.7),
//               ),
//             ),
//             items: items,
//             onChanged: onChanged,
//             style: GoogleFonts.poppins(
//               fontSize: isMobile ? 12 : 14,
//               color: AppColors.textColor,
//             ),
//             decoration: InputDecoration(
//               prefixIcon: Icon(icon, color: AppColors.accentColor, size: 18),
//               filled: true,
//               fillColor: Colors.white,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide.none,
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide(color: AppColors.accentColor, width: 2),
//               ),
//               contentPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16, vertical: isMobile ? 12 : 14),
//             ),
//             dropdownColor: Colors.white,
//             borderRadius: BorderRadius.circular(10),
//             validator: isRequired ? (value) => value == null ? 'Ce champ est requis' : null : null,
//           ),
//         ),
//       ],
//     );
//   }

//   Future<void> _handleSaveGroupe(
//     BuildContext context,
//     bool isEditing,
//     Map<String, dynamic>? groupe,
//     String? selectedPiscineId,
//     String? selectedJour,
//     TextEditingController heureController,
//     String? selectedCoachId,
//     TextEditingController nombreController,
//     TextEditingController nomController,
//   ) async {
//     if (selectedPiscineId == null ||
//         selectedCoachId == null ||
//         selectedJour == null ||
//         heureController.text.trim().isEmpty ||
//         (int.tryParse(nombreController.text) ?? 0) == 0) {
//       _showErrorSnackBar('Tous les champs marqués d\'un * sont requis.');
//       return;
//     }

//     final data = {
//       'piscineId': selectedPiscineId,
//       'jour': selectedJour,
//       'heure': heureController.text.trim(),
//       'coachId': selectedCoachId,
//       'nombreMax': int.parse(nombreController.text),
//       'nom': nomController.text.trim().isEmpty ? null : nomController.text.trim(),
//     };

//     try {
//       if (isEditing) {
//         await _dbService.updateGroupe(groupe!['id'], data);
//         _showSuccessSnackBar('Groupe mis à jour avec succès !');
//       } else {
//         await _dbService.addGroupe(data);
//         _showSuccessSnackBar('Groupe créé avec succès !');
//       }
//       Navigator.pop(context);
//       await _loadData();
//     } catch (e) {
//       _showErrorSnackBar('Erreur lors de la sauvegarde : $e');
//     }
//   }

//   Future<void> _deleteGroupe(Map<String, dynamic> groupe) async {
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
//           'Cette action supprimera définitivement le groupe "${groupe['nom']}" et toutes les données associées. Êtes-vous sûr de vouloir continuer ?',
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
//         await _dbService.deleteGroupe(groupe['id']);
//         _showSuccessSnackBar('Groupe supprimé avec succès');
//         await _loadData();
//       } catch (e) {
//         _showErrorSnackBar('Erreur lors de la suppression : $e');
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(80),
//         child: Container(
//           decoration: BoxDecoration(
//             gradient: AppColors.primaryGradient,
//             boxShadow: [
//               BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2)),
//             ],
//           ),
//           child: AppBar(
//             backgroundColor: Colors.transparent,
//             elevation: 0,
//             centerTitle: false,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back, color: Colors.white),
//               onPressed: () => Navigator.pop(context),
//             ),
//             title: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 8),
//                 Text(
//                   'Gestion des Groupes',
//                   style: GoogleFonts.poppins(
//                     fontSize: 20,
//                     fontWeight: FontWeight.w700,
//                     color: Colors.white,
//                   ),
//                 ),
//                 Text(
//                   '${_groupes.length} groupe${_groupes.length > 1 ? 's' : ''} configuré${_groupes.length > 1 ? 's' : ''}',
//                   style: GoogleFonts.poppins(
//                     fontSize: 11,
//                     fontWeight: FontWeight.w400,
//                     color: Colors.white.withOpacity(0.9),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//       floatingActionButton: ScaleTransition(
//         scale: _fabAnimationController,
//         child: FloatingActionButton.extended(
//           onPressed: () => _showAddEditDialog(),
//           backgroundColor: AppColors.accentColor,
//           elevation: 4,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           icon: const Icon(Icons.add, color: Colors.white, size: 20),
//           label: Text(
//             'Nouveau Groupe',
//             style: GoogleFonts.poppins(
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//         ),
//       ),
//       body: _isLoading
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(color: AppColors.accentColor, strokeWidth: 3),
//                   const SizedBox(height: 16),
//                   Text(
//                     'Chargement des groupes...',
//                     style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
//                   ),
//                 ],
//               ),
//             )
//           : RefreshIndicator(
//               onRefresh: _loadData,
//               color: AppColors.accentColor,
//               backgroundColor: AppColors.lightBackgroundColor,
//               child: _groupes.isEmpty ? _buildEmptyState() : _buildGroupesList(),
//             ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(32),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.groups_outlined,
//               size: 80,
//               color: AppColors.accentColor.withOpacity(0.7),
//             ),
//           ),
//           const SizedBox(height: 24),
//           Text(
//             'Aucun groupe configuré',
//             style: GoogleFonts.poppins(
//               fontSize: 20,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textColor,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Commencez par créer votre premier\ngroupe d\'entraînement',
//             textAlign: TextAlign.center,
//             style: GoogleFonts.poppins(
//               fontSize: 14,
//               color: AppColors.secondaryTextColor,
//               height: 1.4,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildGroupesList() {
//     return AnimatedBuilder(
//       animation: _listAnimationController,
//       builder: (context, child) {
//         return ListView.builder(
//           physics: const BouncingScrollPhysics(),
//           padding: const EdgeInsets.all(16),
//           itemCount: _groupes.length,
//           itemBuilder: (context, index) {
//             final groupe = _groupes[index];
//             final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
//               CurvedAnimation(
//                 parent: _listAnimationController,
//                 curve: Interval(index * 0.1, 0.5 + (index * 0.1), curve: Curves.easeOutBack),
//               ),
//             );
//             return SlideTransition(
//               position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(animation),
//               child: FadeTransition(opacity: animation, child: _buildGroupeCard(groupe, index)),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildGroupeCard(Map<String, dynamic> groupe, int index) {
//     final piscine = _piscines.firstWhere((p) => p['id'] == groupe['piscineId'], orElse: () => {'name': 'Piscine inconnue'});
//     final coach = _coaches.firstWhere((c) => c['id'] == groupe['coachId'], orElse: () => {'name': 'Coach inconnu'});

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4)),
//         ],
//       ),
//       child: Material(
//         borderRadius: BorderRadius.circular(16),
//         color: Colors.white,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(16),
//           onTap: () => _showAddEditDialog(groupe: groupe),
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [
//                             AppColors.accentColor,
//                             AppColors.accentColor.withOpacity(0.8),
//                           ],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(16),
//                         boxShadow: [
//                           BoxShadow(
//                             color: AppColors.accentColor.withOpacity(0.3),
//                             blurRadius: 8,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: Icon(
//                         Icons.groups,
//                         color: Colors.white,
//                         size: 24,
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             groupe['nom'] ?? 'Groupe sans nom',
//                             style: GoogleFonts.poppins(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w700,
//                               color: AppColors.textColor,
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           Wrap(
//                             spacing: 8,
//                             runSpacing: 4,
//                             children: [
//                               _buildInfoChip(
//                                 icon: Icons.pool,
//                                 label: piscine['name'],
//                                 color: Colors.blue,
//                               ),
//                               _buildInfoChip(
//                                 icon: Icons.group,
//                                 label: '${groupe['nombreMax']} max',
//                                 color: Colors.orange,
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                     PopupMenuButton<String>(
//                       icon: Icon(Icons.more_vert, color: AppColors.secondaryTextColor),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                       onSelected: (value) {
//                         if (value == 'edit') {
//                           _showAddEditDialog(groupe: groupe);
//                         } else if (value == 'delete') {
//                           _deleteGroupe(groupe);
//                         } else if (value == 'view_adherents') {
//                           _showOptimizedAdherentsDialog(groupe);
//                         }
//                       },
//                       itemBuilder: (context) => [
//                         PopupMenuItem(
//                           value: 'edit',
//                           child: Row(
//                             children: [
//                               const Icon(Icons.edit, size: 18, color: AppColors.accentColor),
//                               const SizedBox(width: 8),
//                               Text(
//                                 'Modifier',
//                                 style: GoogleFonts.poppins(fontSize: 12),
//                               ),
//                             ],
//                           ),
//                         ),
//                         PopupMenuItem(
//                           value: 'delete',
//                           child: Row(
//                             children: [
//                               const Icon(Icons.delete, size: 18, color: AppColors.errorColor),
//                               const SizedBox(width: 8),
//                               Text(
//                                 'Supprimer',
//                                 style: GoogleFonts.poppins(fontSize: 12),
//                               ),
//                             ],
//                           ),
//                         ),
//                         PopupMenuItem(
//                           value: 'view_adherents',
//                           child: Row(
//                             children: [
//                               const Icon(Icons.group, size: 18, color: AppColors.accentColor),
//                               const SizedBox(width: 8),
//                               Text(
//                                 'Voir les adhérents',
//                                 style: GoogleFonts.poppins(fontSize: 12),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: AppColors.backgroundColor,
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(
//                         Icons.schedule,
//                         color: AppColors.accentColor,
//                         size: 16,
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         '${groupe['jour']} à ${groupe['heure']}',
//                         style: GoogleFonts.poppins(
//                           fontSize: 10,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textColor,
//                         ),
//                       ),
//                       const Spacer(),
//                       Icon(
//                         Icons.person,
//                         color: AppColors.secondaryTextColor,
//                         size: 16,
//                       ),
//                       const SizedBox(width: 4),
//                       Text(
//                         coach['name'],
//                         style: GoogleFonts.poppins(
//                           fontSize: 10,
//                           color: AppColors.secondaryTextColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoChip({
//     required IconData icon,
//     required String label,
//     required Color color,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 14, color: color),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontSize: 9,
//               fontWeight: FontWeight.w600,
//               color: color,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Widget séparé pour la gestion optimisée des adhérents
// class OptimizedAdherentsDialog extends StatefulWidget {
//   final Map<String, dynamic> groupe;
//   final DbService dbService;
//   final bool Function(Map<String, dynamic>) isSubscriptionActive;

//   const OptimizedAdherentsDialog({
//     Key? key,
//     required this.groupe,
//     required this.dbService,
//     required this.isSubscriptionActive,
//   }) : super(key: key);

//   @override
//   _OptimizedAdherentsDialogState createState() => _OptimizedAdherentsDialogState();
// }

// class _OptimizedAdherentsDialogState extends State<OptimizedAdherentsDialog> {
//   final ScrollController _scrollController = ScrollController();
//   final TextEditingController _searchController = TextEditingController();
  
//   List<Map<String, dynamic>> _adherents = [];
//   List<Map<String, dynamic>> _filteredAdherents = [];
//   bool _isLoading = false;
//   bool _hasError = false;
//   String _searchQuery = '';
//   Timer? _searchTimer;

//   @override
//   void initState() {
//     super.initState();
//     _searchController.addListener(_onSearchChanged);
//     _loadAdherents();
//   }

//   @override
//   void dispose() {
//     _scrollController.dispose();
//     _searchController.dispose();
//     _searchTimer?.cancel();
//     super.dispose();
//   }

//   void _onSearchChanged() {
//     _searchTimer?.cancel();
//     _searchTimer = Timer(const Duration(milliseconds: 300), () {
//       if (_searchQuery != _searchController.text) {
//         setState(() {
//           _searchQuery = _searchController.text.toLowerCase();
//           _filterAdherents();
//         });
//       }
//     });
//   }

//   void _filterAdherents() {
//     if (_searchQuery.isEmpty) {
//       _filteredAdherents = List.from(_adherents);
//     } else {
//       _filteredAdherents = _adherents.where((adherent) {
//         final nom = (adherent['nom'] ?? '').toLowerCase();
//         final prenom = (adherent['prenom'] ?? '').toLowerCase();
//         final matricule = (adherent['matricule'] ?? '').toLowerCase();
//         final telephone = (adherent['telephone'] ?? '').toLowerCase();
        
//         return nom.contains(_searchQuery) ||
//                prenom.contains(_searchQuery) ||
//                matricule.contains(_searchQuery) ||
//                telephone.contains(_searchQuery) ||
//                '$prenom $nom'.contains(_searchQuery);
//       }).toList();
//     }
//   }

//   Future<void> _loadAdherents() async {
//     setState(() {
//       _isLoading = true;
//       _hasError = false;
//     });

//     try {
//       // Utilisation de votre méthode existante avec collectionGroup
//       final adherents = await widget.dbService.getAdherentsByGroupeId(widget.groupe['id']);
      
//       // Tri des adhérents par nom
//       adherents.sort((a, b) {
//         final aName = '${a['prenom'] ?? ''} ${a['nom'] ?? ''}'.toLowerCase();
//         final bName = '${b['prenom'] ?? ''} ${b['nom'] ?? ''}'.toLowerCase();
//         return aName.compareTo(bName);
//       });

//       setState(() {
//         _adherents = adherents;
//         _filterAdherents();
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//         _hasError = true;
//       });
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement: $e'),
//             backgroundColor: AppColors.errorColor,
//           ),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 600;
    
//     return Container(
//       height: MediaQuery.of(context).size.height * 0.8,
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(16),
//           topRight: Radius.circular(16),
//         ),
//       ),
//       child: Column(
//         children: [
//           // Handle bar
//           Container(
//             margin: const EdgeInsets.only(top: 8),
//             width: 32,
//             height: 3,
//             decoration: BoxDecoration(
//               color: Colors.grey[300],
//               borderRadius: BorderRadius.circular(1.5),
//             ),
//           ),
          
//           // Header
//           Container(
//             padding: EdgeInsets.all(isMobile ? 12 : 16),
//             child: Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: AppColors.accentColor.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(
//                     Icons.group,
//                     color: AppColors.accentColor,
//                     size: isMobile ? 20 : 22,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Adhérents du groupe',
//                         style: GoogleFonts.poppins(
//                           fontSize: isMobile ? 16 : 18,
//                           fontWeight: FontWeight.w700,
//                           color: AppColors.textColor,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       Text(
//                         'Groupe: ${widget.groupe['nom']} (${_adherents.length} adhérents)',
//                         style: GoogleFonts.poppins(
//                           fontSize: isMobile ? 11 : 12,
//                           color: AppColors.secondaryTextColor,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ],
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: () => Navigator.pop(context),
//                   icon: Icon(Icons.close, color: AppColors.secondaryTextColor, size: 20),
//                 ),
//               ],
//             ),
//           ),

//           // Search bar
//           if (_adherents.isNotEmpty) ...[
//             Container(
//               margin: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 8,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: TextField(
//                 controller: _searchController,
//                 style: GoogleFonts.poppins(
//                   fontSize: isMobile ? 12 : 14,
//                   color: AppColors.textColor,
//                 ),
//                 decoration: InputDecoration(
//                   hintText: 'Rechercher un adhérent...',
//                   hintStyle: GoogleFonts.poppins(
//                     fontSize: isMobile ? 12 : 14,
//                     color: AppColors.secondaryTextColor.withOpacity(0.7),
//                   ),
//                   prefixIcon: Icon(
//                     Icons.search,
//                     color: AppColors.accentColor,
//                     size: 18,
//                   ),
//                   suffixIcon: _searchController.text.isNotEmpty
//                       ? IconButton(
//                           icon: Icon(Icons.clear, color: AppColors.secondaryTextColor, size: 18),
//                           onPressed: () {
//                             _searchController.clear();
//                             setState(() {
//                               _searchQuery = '';
//                               _filterAdherents();
//                             });
//                           },
//                         )
//                       : null,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide.none,
//                   ),
//                   contentPadding: EdgeInsets.symmetric(
//                     horizontal: isMobile ? 12 : 16,
//                     vertical: isMobile ? 10 : 12,
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),
//           ],

//           // Résultats de recherche
//           if (_searchQuery.isNotEmpty && _adherents.isNotEmpty) ...[
//             Container(
//               padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.search_outlined,
//                     size: 16,
//                     color: AppColors.secondaryTextColor,
//                   ),
//                   const SizedBox(width: 4),
//                   Text(
//                     '${_filteredAdherents.length} résultat${_filteredAdherents.length > 1 ? 's' : ''} pour "$_searchQuery"',
//                     style: GoogleFonts.poppins(
//                       fontSize: isMobile ? 11 : 12,
//                       color: AppColors.secondaryTextColor,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 8),
//           ],

//           // Content
//           Expanded(
//             child: _isLoading
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         CircularProgressIndicator(
//                           color: AppColors.accentColor,
//                           strokeWidth: 3,
//                         ),
//                         const SizedBox(height: 16),
//                         Text(
//                           'Chargement des adhérents...',
//                           style: GoogleFonts.poppins(
//                             fontSize: isMobile ? 12 : 14,
//                             color: AppColors.secondaryTextColor,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : _hasError
//                     ? Center(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(
//                               Icons.error_outline,
//                               size: 80,
//                               color: AppColors.errorColor.withOpacity(0.7),
//                             ),
//                             const SizedBox(height: 16),
//                             Text(
//                               'Erreur de chargement',
//                               style: GoogleFonts.poppins(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                                 color: AppColors.textColor,
//                               ),
//                             ),
//                             const SizedBox(height: 8),
//                             ElevatedButton(
//                               onPressed: _loadAdherents,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: AppColors.accentColor,
//                                 foregroundColor: Colors.white,
//                               ),
//                               child: Text('Réessayer'),
//                             ),
//                           ],
//                         ),
//                       )
//                     : _adherents.isEmpty
//                         ? Center(
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(
//                                   Icons.person_off_outlined,
//                                   size: 80,
//                                   color: AppColors.accentColor.withOpacity(0.7),
//                                 ),
//                                 const SizedBox(height: 16),
//                                 Text(
//                                   'Aucun adhérent dans ce groupe',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textColor,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           )
//                         : _filteredAdherents.isEmpty && _searchQuery.isNotEmpty
//                             ? Center(
//                                 child: Column(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Icon(
//                                       Icons.search_off,
//                                       size: 80,
//                                       color: AppColors.accentColor.withOpacity(0.7),
//                                     ),
//                                     const SizedBox(height: 16),
//                                     Text(
//                                       'Aucun résultat pour "$_searchQuery"',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: 16,
//                                         fontWeight: FontWeight.w600,
//                                         color: AppColors.textColor,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 8),
//                                     TextButton(
//                                       onPressed: () {
//                                         _searchController.clear();
//                                         setState(() {
//                                           _searchQuery = '';
//                                           _filterAdherents();
//                                         });
//                                       },
//                                       child: Text(
//                                         'Voir tous les adhérents',
//                                         style: GoogleFonts.poppins(
//                                           color: AppColors.accentColor,
//                                           fontWeight: FontWeight.w600,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               )
//                             : RefreshIndicator(
//                                 onRefresh: _loadAdherents,
//                                 color: AppColors.accentColor,
//                                 child: ListView.builder(
//                                   controller: _scrollController,
//                                   physics: const AlwaysScrollableScrollPhysics(),
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: isMobile ? 12 : 16, 
//                                     vertical: 8
//                                   ),
//                                   itemCount: _filteredAdherents.length,
//                                   itemBuilder: (context, index) {
//                                     final adherent = _filteredAdherents[index];
//                                     final isActive = widget.isSubscriptionActive(adherent);
                                    
//                                     return AnimatedContainer(
//                                       duration: const Duration(milliseconds: 200),
//                                       margin: const EdgeInsets.symmetric(vertical: 6),
//                                       decoration: BoxDecoration(
//                                         color: isActive 
//                                             ? Colors.green.withOpacity(0.05) 
//                                             : AppColors.errorColor.withOpacity(0.05),
//                                         border: Border(
//                                           left: BorderSide(
//                                             color: isActive ? Colors.green : AppColors.errorColor,
//                                             width: 4,
//                                           ),
//                                         ),
//                                         borderRadius: BorderRadius.circular(14),
//                                         boxShadow: [
//                                           BoxShadow(
//                                             color: Colors.black.withOpacity(0.08),
//                                             blurRadius: 8,
//                                             offset: const Offset(0, 3),
//                                           ),
//                                         ],
//                                       ),
//                                       child: Material(
//                                         color: Colors.white,
//                                         borderRadius: BorderRadius.circular(14),
//                                         child: InkWell(
//                                           borderRadius: BorderRadius.circular(14),
//                                           onTap: () {}, // Future interactivity
//                                           child: ListTile(
//                                             contentPadding: EdgeInsets.symmetric(
//                                               horizontal: isMobile ? 12 : 16,
//                                               vertical: isMobile ? 10 : 12,
//                                             ),
//                                             leading: Container(
//                                               padding: const EdgeInsets.all(8),
//                                               decoration: BoxDecoration(
//                                                 color: (isActive ? Colors.green : AppColors.errorColor)
//                                                     .withOpacity(0.1),
//                                                 borderRadius: BorderRadius.circular(8),
//                                               ),
//                                               child: Text(
//                                                 '${index + 1}.',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: isMobile ? 14 : 16,
//                                                   fontWeight: FontWeight.w700,
//                                                   color: isActive ? Colors.green : AppColors.errorColor,
//                                                 ),
//                                               ),
//                                             ),
//                                             title: Text(
//                                               '${adherent['prenom'] ?? ''} ${adherent['nom'] ?? ''}',
//                                               style: GoogleFonts.poppins(
//                                                 fontSize: isMobile ? 14 : 16,
//                                                 fontWeight: FontWeight.w600,
//                                                 color: AppColors.textColor,
//                                               ),
//                                             ),
//                                             subtitle: Column(
//                                               crossAxisAlignment: CrossAxisAlignment.start,
//                                               children: [
//                                                 Text(
//                                                   'Matricule: ${adherent['matricule'] ?? 'Non spécifié'}',
//                                                   style: GoogleFonts.poppins(
//                                                     fontSize: isMobile ? 12 : 13,
//                                                     color: AppColors.secondaryTextColor,
//                                                   ),
//                                                 ),
//                                                 const SizedBox(height: 4),
//                                                 Container(
//                                                   padding: const EdgeInsets.symmetric(
//                                                     horizontal: 8,
//                                                     vertical: 4,
//                                                   ),
//                                                   decoration: BoxDecoration(
//                                                     color: isActive 
//                                                         ? Colors.green.withOpacity(0.1) 
//                                                         : AppColors.errorColor.withOpacity(0.1),
//                                                     borderRadius: BorderRadius.circular(8),
//                                                   ),
//                                                   child: Text(
//                                                     isActive ? 'Actif' : 'Expiré',
//                                                     style: GoogleFonts.poppins(
//                                                       fontSize: isMobile ? 12 : 13,
//                                                       fontWeight: FontWeight.w600,
//                                                       color: isActive ? Colors.green : AppColors.errorColor,
//                                                     ),
//                                                   ),
//                                                 ),
//                                                 const SizedBox(height: 4),
//                                                 Row(
//                                                   children: [
//                                                     Icon(
//                                                       Icons.phone,
//                                                       size: isMobile ? 14 : 16,
//                                                       color: AppColors.secondaryTextColor,
//                                                     ),
//                                                     const SizedBox(width: 4),
//                                                     Text(
//                                                       'Tél: ${adherent['telephone'] ?? 'Non spécifié'}',
//                                                       style: GoogleFonts.poppins(
//                                                         fontSize: isMobile ? 12 : 13,
//                                                         color: AppColors.secondaryTextColor,
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               ),
//           ),
//         ],
//       ),
//     );
//   }}


// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'dart:async';

// class GroupManagementPage extends StatefulWidget {
//   const GroupManagementPage({super.key});

//   @override
//   _GroupManagementPageState createState() => _GroupManagementPageState();
// }

// class _GroupManagementPageState extends State<GroupManagementPage> with TickerProviderStateMixin {
//   final DbService _dbService = DbService();
//   List<Map<String, dynamic>> _groupes = [];
//   List<Map<String, dynamic>> _piscines = [];
//   List<Map<String, dynamic>> _coaches = [];
//   bool _isLoading = true;
//   late AnimationController _fabAnimationController;
//   late AnimationController _listAnimationController;

//   final List<String> _jours = [
//     'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _fabAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 200),
//       vsync: this,
//     );
//     _listAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 600),
//       vsync: this,
//     );
//     _loadData();
//   }

//   @override
//   void dispose() {
//     _fabAnimationController.dispose();
//     _listAnimationController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadData() async {
//     setState(() => _isLoading = true);
//     try {
//       _groupes = await _dbService.getAllGroupes();
//       _piscines = await _dbService.getAllPiscines();
//       _coaches = await _dbService.getAllCoaches();
//       setState(() => _isLoading = false);
//       _listAnimationController.forward();
//       _fabAnimationController.forward();
//     } catch (e) {
//       setState(() => _isLoading = false);
//       _showErrorSnackBar('Erreur lors du chargement : $e');
//     }
//   }

//   void _showErrorSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.error_outline, color: Colors.white, size: 16),
//             const SizedBox(width: 6),
//             Expanded(
//               child: Text(
//                 message,
//                 style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: AppColors.errorColor,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         margin: const EdgeInsets.all(12),
//       ),
//     );
//   }

//   void _showSuccessSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.check_circle_outline, color: Colors.white, size: 16),
//             const SizedBox(width: 6),
//             Expanded(
//               child: Text(
//                 message,
//                 style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500),
//                 maxLines: 2,
//                 overflow: TextOverflow.ellipsis,
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: Colors.green,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//         margin: const EdgeInsets.all(12),
//       ),
//     );
//   }

//   bool _isSubscriptionActive(Map<String, dynamic> adherent) {
//     final subscription = adherent['subscriptions'];
//     if (subscription == null || subscription['endDate'] == null) return false;
//     final endDate = subscription['endDate'] is DateTime
//         ? subscription['endDate'] as DateTime
//         : (subscription['endDate'].toDate() as DateTime);
//     return endDate.isAfter(DateTime.now());
//   }

//   // Méthode optimisée pour charger les adhérents avec pagination
//   Future<void> _showOptimizedAdherentsDialog(Map<String, dynamic> groupe) async {
//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => OptimizedAdherentsDialog(
//         groupe: groupe,
//         dbService: _dbService,
//         isSubscriptionActive: _isSubscriptionActive,
//       ),
//     );
//   }

//   void _showAddEditDialog({Map<String, dynamic>? groupe}) {
//     final isEditing = groupe != null;
//     String? selectedPiscineId = groupe?['piscineId'];
//     String? selectedCoachId = groupe?['coachId'];
//     String? selectedJour = groupe?['jour'];
//     final heureController = TextEditingController(text: groupe?['heure'] ?? '');
//     final nombreController = TextEditingController(text: groupe?['nombreMax']?.toString() ?? '10');
//     final nomController = TextEditingController(text: groupe?['nom'] ?? '');
//     bool generateNom = groupe == null || groupe['nom'] == null;

//     showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => LayoutBuilder(
//         builder: (context, constraints) {
//           final isMobile = constraints.maxWidth < 600;

//           String getGeneratedNom() {
//             final piscine = _piscines.firstWhere(
//               (p) => p['id'] == selectedPiscineId,
//               orElse: () => {'name': 'Piscine'},
//             );
//             final coach = _coaches.firstWhere(
//               (c) => c['id'] == selectedCoachId,
//               orElse: () => {'name': 'Coach'},
//             );
//             return '${piscine['name']} - ${selectedJour ?? 'Jour'} ${heureController.text} - ${coach['name']}';
//           }

//           if (generateNom) {
//             nomController.text = getGeneratedNom();
//           }

//           return StatefulBuilder(
//             builder: (BuildContext context, StateSetter setDialogState) {
//               return Container(
//                 height: MediaQuery.of(context).size.height * 0.8,
//                 decoration: BoxDecoration(
//                   color: AppColors.lightBackgroundColor,
//                   borderRadius: const BorderRadius.only(
//                     topLeft: Radius.circular(16),
//                     topRight: Radius.circular(16),
//                   ),
//                 ),
//                 child: Column(
//                   children: [
//                     Container(
//                       margin: const EdgeInsets.only(top: 8),
//                       width: 32,
//                       height: 3,
//                       decoration: BoxDecoration(
//                         color: Colors.grey[300],
//                         borderRadius: BorderRadius.circular(1.5),
//                       ),
//                     ),
//                     Container(
//                       padding: EdgeInsets.all(isMobile ? 12 : 16),
//                       child: Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.all(6),
//                             decoration: BoxDecoration(
//                               color: AppColors.accentColor.withOpacity(0.1),
//                               borderRadius: BorderRadius.circular(8),
//                             ),
//                             child: Icon(
//                               isEditing ? Icons.edit : Icons.groups_outlined,
//                               color: AppColors.accentColor,
//                               size: isMobile ? 20 : 22,
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   isEditing ? 'Modifier le Groupe' : 'Nouveau Groupe',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: isMobile ? 16 : 18,
//                                     fontWeight: FontWeight.w700,
//                                     color: AppColors.textColor,
//                                   ),
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 Text(
//                                   isEditing
//                                       ? 'Modifiez les détails du groupe'
//                                       : 'Créez un nouveau groupe d\'entraînement',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: isMobile ? 11 : 12,
//                                     color: AppColors.secondaryTextColor,
//                                   ),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                               ],
//                             ),
//                           ),
//                           IconButton(
//                             onPressed: () => Navigator.pop(context),
//                             icon: Icon(Icons.close, color: AppColors.secondaryTextColor, size: 20),
//                           ),
//                         ],
//                       ),
//                     ),
//                     Expanded(
//                       child: SingleChildScrollView(
//                         padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
//                         child: Column(
//                           children: [
//                             const SizedBox(height: 8),
//                             _buildDropdownField(
//                               label: 'Piscine',
//                               hint: 'Sélectionnez une piscine',
//                               icon: Icons.pool_outlined,
//                               value: selectedPiscineId,
//                               items: _piscines.map((p) => DropdownMenuItem<String>(
//                                     value: p['id'],
//                                     child: Text(
//                                       p['name'],
//                                       maxLines: 1,
//                                       overflow: TextOverflow.ellipsis,
//                                       style: TextStyle(fontSize: isMobile ? 12 : 14),
//                                     ),
//                                   )).toList(),
//                               onChanged: (value) {
//                                 setDialogState(() {
//                                   selectedPiscineId = value;
//                                   if (generateNom) nomController.text = getGeneratedNom();
//                                 });
//                               },
//                               isRequired: true,
//                               isMobile: isMobile,
//                             ),
//                             const SizedBox(height: 12),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: _buildDropdownField(
//                                     label: 'Jour',
//                                     hint: 'Jour',
//                                     icon: Icons.calendar_today_outlined,
//                                     value: selectedJour,
//                                     items: _jours.map((jour) => DropdownMenuItem<String>(
//                                           value: jour,
//                                           child: Text(
//                                             jour,
//                                             maxLines: 1,
//                                             overflow: TextOverflow.ellipsis,
//                                             style: TextStyle(fontSize: isMobile ? 12 : 14),
//                                           ),
//                                         )).toList(),
//                                     onChanged: (value) {
//                                       setDialogState(() {
//                                         selectedJour = value;
//                                         if (generateNom) nomController.text = getGeneratedNom();
//                                       });
//                                     },
//                                     isRequired: true,
//                                     isMobile: isMobile,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   child: _buildFormField(
//                                     controller: heureController,
//                                     label: 'Heure',
//                                     hint: '14:30',
//                                     icon: Icons.access_time_outlined,
//                                     isRequired: true,
//                                     isMobile: isMobile,
//                                     onChanged: () {
//                                       if (generateNom) nomController.text = getGeneratedNom();
//                                     },
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   flex: 3,
//                                   child: _buildDropdownField(
//                                     label: 'Coach',
//                                     hint: 'Sélectionnez un coach',
//                                     icon: Icons.person_outline,
//                                     value: selectedCoachId,
//                                     items: _coaches.map((c) => DropdownMenuItem<String>(
//                                           value: c['id'],
//                                           child: Text(
//                                             c['name'],
//                                             maxLines: 1,
//                                             overflow: TextOverflow.ellipsis,
//                                             style: TextStyle(fontSize: isMobile ? 12 : 14),
//                                           ),
//                                         )).toList(),
//                                     onChanged: (value) {
//                                       setDialogState(() {
//                                         selectedCoachId = value;
//                                         if (generateNom) nomController.text = getGeneratedNom();
//                                       });
//                                     },
//                                     isRequired: true,
//                                     isMobile: isMobile,
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   flex: 1,
//                                   child: _buildFormField(
//                                     controller: nombreController,
//                                     label: 'Capacité ',
//                                     hint: '20',
//                                     icon: Icons.group_outlined,
//                                     keyboardType: TextInputType.number,
//                                     isRequired: true,
//                                     isMobile: isMobile,
//                                     inputFormatters: [
//                                       FilteringTextInputFormatter.digitsOnly,
//                                       LengthLimitingTextInputFormatter(2),
//                                     ],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             const SizedBox(height: 12),
//                             _buildFormField(
//                               controller: nomController,
//                               label: 'Nom du groupe',
//                               hint: 'Nom personnalisé (optionnel)',
//                               icon: Icons.label_outline,
//                               helperText: generateNom ? 'Nom généré automatiquement' : 'Nom personnalisé',
//                               readOnly: generateNom,
//                               isMobile: isMobile,
//                             ),
//                             const SizedBox(height: 12),
//                             Container(
//                               decoration: BoxDecoration(
//                                 color: AppColors.accentColor.withOpacity(0.05),
//                                 borderRadius: BorderRadius.circular(8),
//                                 border: Border.all(color: AppColors.accentColor.withOpacity(0.1)),
//                               ),
//                               child: CheckboxListTile(
//                                 title: Text(
//                                   'Génération automatique du nom',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: isMobile ? 12 : 13,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textColor,
//                                   ),
//                                   maxLines: 1,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 subtitle: Text(
//                                   'Le nom sera créé à partir des informations du groupe',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: isMobile ? 10 : 11,
//                                     color: AppColors.secondaryTextColor,
//                                   ),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 value: generateNom,
//                                 activeColor: AppColors.accentColor,
//                                 onChanged: (value) {
//                                   setDialogState(() {
//                                     generateNom = value!;
//                                     if (generateNom) nomController.text = getGeneratedNom();
//                                   });
//                                 },
//                                 dense: true,
//                               ),
//                             ),
//                             const SizedBox(height: 24),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: OutlinedButton(
//                                     onPressed: () => Navigator.pop(context),
//                                     style: OutlinedButton.styleFrom(
//                                       side: BorderSide(color: AppColors.secondaryTextColor.withOpacity(0.3)),
//                                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                                       padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 14),
//                                     ),
//                                     child: Text(
//                                       'Annuler',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: isMobile ? 12 : 13,
//                                         fontWeight: FontWeight.w600,
//                                         color: AppColors.secondaryTextColor,
//                                       ),
//                                     ),
//                                   ),
//                                 ),
//                                 const SizedBox(width: 8),
//                                 Expanded(
//                                   flex: 2,
//                                   child: ElevatedButton(
//                                     onPressed: () => _handleSaveGroupe(
//                                       context,
//                                       isEditing,
//                                       groupe,
//                                       selectedPiscineId,
//                                       selectedJour,
//                                       heureController,
//                                       selectedCoachId,
//                                       nombreController,
//                                       nomController,
//                                     ),
//                                     style: ElevatedButton.styleFrom(
//                                       backgroundColor: AppColors.accentColor,
//                                       foregroundColor: Colors.white,
//                                       elevation: 2,
//                                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//                                       padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 14),
//                                     ),
//                                     child: Row(
//                                       mainAxisAlignment: MainAxisAlignment.center,
//                                       children: [
//                                         Icon(isEditing ? Icons.update : Icons.add, size: 16),
//                                         const SizedBox(width: 6),
//                                         Text(
//                                           isEditing ? 'Mettre à jour' : 'Créer le groupe',
//                                           style: GoogleFonts.poppins(
//                                             fontSize: isMobile ? 12 : 13,
//                                             fontWeight: FontWeight.w600,
//                                           ),
//                                           maxLines: 1,
//                                           overflow: TextOverflow.ellipsis,
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 16),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               );
//             },
//           );
//         },
//       ),
//     ).whenComplete(() {
//       heureController.dispose();
//       nombreController.dispose();
//       nomController.dispose();
//     });
//   }

//   Widget _buildFormField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required IconData icon,
//     TextInputType? keyboardType,
//     bool isRequired = false,
//     String? helperText,
//     bool readOnly = false,
//     VoidCallback? onChanged,
//     required bool isMobile,
//     List<TextInputFormatter>? inputFormatters,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: label,
//             style: GoogleFonts.poppins(
//               fontSize: isMobile ? 12 : 14,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textColor,
//             ),
//             children: [
//               if (isRequired)
//                 TextSpan(
//                   text: ' *',
//                   style: TextStyle(color: AppColors.errorColor),
//                 ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 6),
//         Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(10),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 6,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: TextField(
//             controller: controller,
//             keyboardType: keyboardType,
//             readOnly: readOnly,
//             inputFormatters: inputFormatters,
//             onChanged: onChanged != null ? (_) => onChanged() : null,
//             style: GoogleFonts.poppins(
//               fontSize: isMobile ? 12 : 14,
//               color: readOnly ? AppColors.secondaryTextColor : AppColors.textColor,
//             ),
//             decoration: InputDecoration(
//               hintText: hint,
//               hintStyle: GoogleFonts.poppins(
//                 fontSize: isMobile ? 12 : 14,
//                 color: AppColors.secondaryTextColor.withOpacity(0.7),
//               ),
//               prefixIcon: Icon(icon, color: AppColors.accentColor, size: 18),
//               filled: true,
//               fillColor: readOnly ? Colors.grey.withOpacity(0.1) : Colors.white,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide.none,
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide(color: AppColors.accentColor, width: 2),
//               ),
//               contentPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16, vertical: isMobile ? 12 : 14),
//             ),
//           ),
//         ),
//         if (helperText != null) ...[
//           const SizedBox(height: 4),
//           Text(
//             helperText,
//             style: GoogleFonts.poppins(
//               fontSize: isMobile ? 10 : 12,
//               color: AppColors.secondaryTextColor.withOpacity(0.8),
//             ),
//           ),
//         ],
//       ],
//     );
//   }

//   Widget _buildDropdownField({
//     required String label,
//     required String hint,
//     required IconData icon,
//     required String? value,
//     required List<DropdownMenuItem<String>> items,
//     required ValueChanged<String?> onChanged,
//     bool isRequired = false,
//     required bool isMobile,
//   }) {
//     final bool valueExists = value != null && items.any((item) => item.value == value);
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: label,
//             style: GoogleFonts.poppins(
//               fontSize: isMobile ? 12 : 14,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textColor,
//             ),
//             children: [
//               if (isRequired)
//                 TextSpan(
//                   text: ' *',
//                   style: TextStyle(color: AppColors.errorColor),
//                 ),
//             ],
//           ),
//         ),
//         const SizedBox(height: 6),
//         Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(10),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 6,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: DropdownButtonFormField<String>(
//             value: valueExists ? value : null,
//             hint: Text(
//               hint,
//               style: GoogleFonts.poppins(
//                 fontSize: isMobile ? 12 : 14,
//                 color: AppColors.secondaryTextColor.withOpacity(0.7),
//               ),
//             ),
//             items: items,
//             onChanged: onChanged,
//             style: GoogleFonts.poppins(
//               fontSize: isMobile ? 12 : 14,
//               color: AppColors.textColor,
//             ),
//             decoration: InputDecoration(
//               prefixIcon: Icon(icon, color: AppColors.accentColor, size: 18),
//               filled: true,
//               fillColor: Colors.white,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide.none,
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(10),
//                 borderSide: BorderSide(color: AppColors.accentColor, width: 2),
//               ),
//               contentPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16, vertical: isMobile ? 12 : 14),
//             ),
//             dropdownColor: Colors.white,
//             borderRadius: BorderRadius.circular(10),
//             validator: isRequired ? (value) => value == null ? 'Ce champ est requis' : null : null,
//           ),
//         ),
//       ],
//     );
//   }

//   Future<void> _handleSaveGroupe(
//     BuildContext context,
//     bool isEditing,
//     Map<String, dynamic>? groupe,
//     String? selectedPiscineId,
//     String? selectedJour,
//     TextEditingController heureController,
//     String? selectedCoachId,
//     TextEditingController nombreController,
//     TextEditingController nomController,
//   ) async {
//     if (selectedPiscineId == null ||
//         selectedCoachId == null ||
//         selectedJour == null ||
//         heureController.text.trim().isEmpty ||
//         (int.tryParse(nombreController.text) ?? 0) == 0) {
//       _showErrorSnackBar('Tous les champs marqués d\'un * sont requis.');
//       return;
//     }

//     final data = {
//       'piscineId': selectedPiscineId,
//       'jour': selectedJour,
//       'heure': heureController.text.trim(),
//       'coachId': selectedCoachId,
//       'nombreMax': int.parse(nombreController.text),
//       'nom': nomController.text.trim().isEmpty ? null : nomController.text.trim(),
//     };

//     try {
//       if (isEditing) {
//         await _dbService.updateGroupe(groupe!['id'], data);
//         _showSuccessSnackBar('Groupe mis à jour avec succès !');
//       } else {
//         await _dbService.addGroupe(data);
//         _showSuccessSnackBar('Groupe créé avec succès !');
//       }
//       Navigator.pop(context);
//       await _loadData();
//     } catch (e) {
//       _showErrorSnackBar('Erreur lors de la sauvegarde : $e');
//     }
//   }

//   Future<void> _deleteGroupe(Map<String, dynamic> groupe) async {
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
//           'Cette action supprimera définitivement le groupe "${groupe['nom']}" et toutes les données associées. Êtes-vous sûr de vouloir continuer ?',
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
//         await _dbService.deleteGroupe(groupe['id']);
//         _showSuccessSnackBar('Groupe supprimé avec succès');
//         await _loadData();
//       } catch (e) {
//         _showErrorSnackBar('Erreur lors de la suppression : $e');
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: PreferredSize(
//         preferredSize: const Size.fromHeight(80),
//         child: Container(
//           decoration: BoxDecoration(
//             gradient: AppColors.primaryGradient,
//             boxShadow: [
//               BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2)),
//             ],
//           ),
//           child: AppBar(
//             backgroundColor: Colors.transparent,
//             elevation: 0,
//             centerTitle: false,
//             leading: IconButton(
//               icon: const Icon(Icons.arrow_back, color: Colors.white),
//               onPressed: () => Navigator.pop(context),
//             ),
//             title: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 8),
//                 Text(
//                   'Gestion des Groupes',
//                   style: GoogleFonts.poppins(
//                     fontSize: 20,
//                     fontWeight: FontWeight.w700,
//                     color: Colors.white,
//                   ),
//                 ),
//                 Text(
//                   '${_groupes.length} groupe${_groupes.length > 1 ? 's' : ''} configuré${_groupes.length > 1 ? 's' : ''}',
//                   style: GoogleFonts.poppins(
//                     fontSize: 11,
//                     fontWeight: FontWeight.w400,
//                     color: Colors.white.withOpacity(0.9),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//       floatingActionButton: ScaleTransition(
//         scale: _fabAnimationController,
//         child: FloatingActionButton.extended(
//           onPressed: () => _showAddEditDialog(),
//           backgroundColor: AppColors.accentColor,
//           elevation: 4,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           icon: const Icon(Icons.add, color: Colors.white, size: 20),
//           label: Text(
//             'Nouveau Groupe',
//             style: GoogleFonts.poppins(
//               fontSize: 14,
//               fontWeight: FontWeight.w600,
//               color: Colors.white,
//             ),
//           ),
//         ),
//       ),
//       body: _isLoading
//           ? Center(
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   CircularProgressIndicator(color: AppColors.accentColor, strokeWidth: 3),
//                   const SizedBox(height: 16),
//                   Text(
//                     'Chargement des groupes...',
//                     style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
//                   ),
//                 ],
//               ),
//             )
//           : RefreshIndicator(
//               onRefresh: _loadData,
//               color: AppColors.accentColor,
//               backgroundColor: AppColors.lightBackgroundColor,
//               child: _groupes.isEmpty ? _buildEmptyState() : _buildGroupesList(),
//             ),
//     );
//   }

//   Widget _buildEmptyState() {
//     return Center(
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           Container(
//             padding: const EdgeInsets.all(32),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               shape: BoxShape.circle,
//             ),
//             child: Icon(
//               Icons.groups_outlined,
//               size: 80,
//               color: AppColors.accentColor.withOpacity(0.7),
//             ),
//           ),
//           const SizedBox(height: 24),
//           Text(
//             'Aucun groupe configuré',
//             style: GoogleFonts.poppins(
//               fontSize: 20,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textColor,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Commencez par créer votre premier\ngroupe d\'entraînement',
//             textAlign: TextAlign.center,
//             style: GoogleFonts.poppins(
//               fontSize: 14,
//               color: AppColors.secondaryTextColor,
//               height: 1.4,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildGroupesList() {
//     return AnimatedBuilder(
//       animation: _listAnimationController,
//       builder: (context, child) {
//         return ListView.builder(
//           physics: const BouncingScrollPhysics(),
//           padding: const EdgeInsets.all(16),
//           itemCount: _groupes.length,
//           itemBuilder: (context, index) {
//             final groupe = _groupes[index];
//             double start = index * 0.1;
//             double end = 0.5 + (index * 0.1);
//             start = start.clamp(0.0, 1.0);
//             end = end.clamp(start, 1.0);
//             final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
//               CurvedAnimation(
//                 parent: _listAnimationController,
//                 curve: Interval(start, end, curve: Curves.easeOutBack),
//               ),
//             );
//             return SlideTransition(
//               position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(animation),
//               child: FadeTransition(opacity: animation, child: _buildGroupeCard(groupe, index)),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildGroupeCard(Map<String, dynamic> groupe, int index) {
//     final piscine = _piscines.firstWhere((p) => p['id'] == groupe['piscineId'], orElse: () => {'name': 'Piscine inconnue'});
//     final coach = _coaches.firstWhere((c) => c['id'] == groupe['coachId'], orElse: () => {'name': 'Coach inconnu'});

//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4)),
//         ],
//       ),
//       child: Material(
//         borderRadius: BorderRadius.circular(16),
//         color: Colors.white,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(16),
//           onTap: () => _showAddEditDialog(groupe: groupe),
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [
//                             AppColors.accentColor,
//                             AppColors.accentColor.withOpacity(0.8),
//                           ],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(16),
//                         boxShadow: [
//                           BoxShadow(
//                             color: AppColors.accentColor.withOpacity(0.3),
//                             blurRadius: 8,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: Icon(
//                         Icons.groups,
//                         color: Colors.white,
//                         size: 24,
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             groupe['nom'] ?? 'Groupe sans nom',
//                             style: GoogleFonts.poppins(
//                               fontSize: 13,
//                               fontWeight: FontWeight.w700,
//                               color: AppColors.textColor,
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           Wrap(
//                             spacing: 8,
//                             runSpacing: 4,
//                             children: [
//                               _buildInfoChip(
//                                 icon: Icons.pool,
//                                 label: piscine['name'],
//                                 color: Colors.blue,
//                               ),
//                               _buildInfoChip(
//                                 icon: Icons.group,
//                                 label: '${groupe['nombreMax']} max',
//                                 color: Colors.orange,
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                     PopupMenuButton<String>(
//                       icon: Icon(Icons.more_vert, color: AppColors.secondaryTextColor),
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                       onSelected: (value) {
//                         if (value == 'edit') {
//                           _showAddEditDialog(groupe: groupe);
//                         } else if (value == 'delete') {
//                           _deleteGroupe(groupe);
//                         } else if (value == 'view_adherents') {
//                           _showOptimizedAdherentsDialog(groupe);
//                         }
//                       },
//                       itemBuilder: (context) => [
//                         PopupMenuItem(
//                           value: 'edit',
//                           child: Row(
//                             children: [
//                               const Icon(Icons.edit, size: 18, color: AppColors.accentColor),
//                               const SizedBox(width: 8),
//                               Text(
//                                 'Modifier',
//                                 style: GoogleFonts.poppins(fontSize: 12),
//                               ),
//                             ],
//                           ),
//                         ),
//                         PopupMenuItem(
//                           value: 'delete',
//                           child: Row(
//                             children: [
//                               const Icon(Icons.delete, size: 18, color: AppColors.errorColor),
//                               const SizedBox(width: 8),
//                               Text(
//                                 'Supprimer',
//                                 style: GoogleFonts.poppins(fontSize: 12),
//                               ),
//                             ],
//                           ),
//                         ),
//                         PopupMenuItem(
//                           value: 'view_adherents',
//                           child: Row(
//                             children: [
//                               const Icon(Icons.group, size: 18, color: AppColors.accentColor),
//                               const SizedBox(width: 8),
//                               Text(
//                                 'Voir les adhérents',
//                                 style: GoogleFonts.poppins(fontSize: 12),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 Container(
//                   padding: const EdgeInsets.all(12),
//                   decoration: BoxDecoration(
//                     color: AppColors.backgroundColor,
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Row(
//                     children: [
//                       Icon(
//                         Icons.schedule,
//                         color: AppColors.accentColor,
//                         size: 16,
//                       ),
//                       const SizedBox(width: 8),
//                       Text(
//                         '${groupe['jour']} à ${groupe['heure']}',
//                         style: GoogleFonts.poppins(
//                           fontSize: 10,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.textColor,
//                         ),
//                       ),
//                       const Spacer(),
//                       Icon(
//                         Icons.person,
//                         color: AppColors.secondaryTextColor,
//                         size: 16,
//                       ),
//                       const SizedBox(width: 4),
//                       Text(
//                         coach['name'],
//                         style: GoogleFonts.poppins(
//                           fontSize: 10,
//                           color: AppColors.secondaryTextColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildInfoChip({
//     required IconData icon,
//     required String label,
//     required Color color,
//   }) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.1),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 14, color: color),
//           const SizedBox(width: 4),
//           Text(
//             label,
//             style: GoogleFonts.poppins(
//               fontSize: 9,
//               fontWeight: FontWeight.w600,
//               color: color,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Widget séparé pour la gestion optimisée des adhérents
// class OptimizedAdherentsDialog extends StatefulWidget {
//   final Map<String, dynamic> groupe;
//   final DbService dbService;
//   final bool Function(Map<String, dynamic>) isSubscriptionActive;

//   const OptimizedAdherentsDialog({
//     Key? key,
//     required this.groupe,
//     required this.dbService,
//     required this.isSubscriptionActive,
//   }) : super(key: key);

//   @override
//   _OptimizedAdherentsDialogState createState() => _OptimizedAdherentsDialogState();
// }

// class _OptimizedAdherentsDialogState extends State<OptimizedAdherentsDialog> {
//   final ScrollController _scrollController = ScrollController();
//   final TextEditingController _searchController = TextEditingController();
  
//   List<Map<String, dynamic>> _adherents = [];
//   List<Map<String, dynamic>> _filteredAdherents = [];
//   bool _isLoading = false;
//   bool _hasError = false;
//   String _searchQuery = '';
//   Timer? _searchTimer;

//   @override
//   void initState() {
//     super.initState();
//     _searchController.addListener(_onSearchChanged);
//     _loadAdherents();
//   }

//   @override
//   void dispose() {
//     _scrollController.dispose();
//     _searchController.dispose();
//     _searchTimer?.cancel();
//     super.dispose();
//   }

//   void _onSearchChanged() {
//     _searchTimer?.cancel();
//     _searchTimer = Timer(const Duration(milliseconds: 300), () {
//       if (_searchQuery != _searchController.text) {
//         setState(() {
//           _searchQuery = _searchController.text.toLowerCase();
//           _filterAdherents();
//         });
//       }
//     });
//   }

//   void _filterAdherents() {
//     if (_searchQuery.isEmpty) {
//       _filteredAdherents = List.from(_adherents);
//     } else {
//       _filteredAdherents = _adherents.where((adherent) {
//         final nom = (adherent['nom'] ?? '').toLowerCase();
//         final prenom = (adherent['prenom'] ?? '').toLowerCase();
//         final matricule = (adherent['matricule'] ?? '').toLowerCase();
//         final telephone = (adherent['telephone'] ?? '').toLowerCase();
        
//         return nom.contains(_searchQuery) ||
//                prenom.contains(_searchQuery) ||
//                matricule.contains(_searchQuery) ||
//                telephone.contains(_searchQuery) ||
//                '$prenom $nom'.contains(_searchQuery);
//       }).toList();
//     }
//   }

//   Future<void> _loadAdherents() async {
//     setState(() {
//       _isLoading = true;
//       _hasError = false;
//     });

//     try {
//       // Utilisation de votre méthode existante avec collectionGroup
//       final adherents = await widget.dbService.getAdherentsByGroupeId(widget.groupe['id']);
      
//       // Tri des adhérents par nom
//       adherents.sort((a, b) {
//         final aName = '${a['prenom'] ?? ''} ${a['nom'] ?? ''}'.toLowerCase();
//         final bName = '${b['prenom'] ?? ''} ${b['nom'] ?? ''}'.toLowerCase();
//         return aName.compareTo(bName);
//       });

//       setState(() {
//         _adherents = adherents;
//         _filterAdherents();
//         _isLoading = false;
//       });
//     } catch (e) {
//       setState(() {
//         _isLoading = false;
//         _hasError = true;
//       });
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement: $e'),
//             backgroundColor: AppColors.errorColor,
//           ),
//         );
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 600;
    
//     return Container(
//       height: MediaQuery.of(context).size.height * 0.8,
//       decoration: BoxDecoration(
//         color: AppColors.lightBackgroundColor,
//         borderRadius: const BorderRadius.only(
//           topLeft: Radius.circular(16),
//           topRight: Radius.circular(16),
//         ),
//       ),
//       child: Column(
//         children: [
//           // Handle bar
//           Container(
//             margin: const EdgeInsets.only(top: 8),
//             width: 32,
//             height: 3,
//             decoration: BoxDecoration(
//               color: Colors.grey[300],
//               borderRadius: BorderRadius.circular(1.5),
//             ),
//           ),
          
//           // Header
//           Container(
//             padding: EdgeInsets.all(isMobile ? 12 : 16),
//             child: Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: AppColors.accentColor.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(
//                     Icons.group,
//                     color: AppColors.accentColor,
//                     size: isMobile ? 20 : 22,
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         'Adhérents du groupe',
//                         style: GoogleFonts.poppins(
//                           fontSize: isMobile ? 16 : 18,
//                           fontWeight: FontWeight.w700,
//                           color: AppColors.textColor,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       Text(
//                         'Groupe: ${widget.groupe['nom']} (${_adherents.length} adhérents)',
//                         style: GoogleFonts.poppins(
//                           fontSize: isMobile ? 11 : 12,
//                           color: AppColors.secondaryTextColor,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                     ],
//                   ),
//                 ),
//                 IconButton(
//                   onPressed: () => Navigator.pop(context),
//                   icon: Icon(Icons.close, color: AppColors.secondaryTextColor, size: 20),
//                 ),
//               ],
//             ),
//           ),

//           // Search bar
//           if (_adherents.isNotEmpty) ...[
//             Container(
//               margin: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(12),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.05),
//                     blurRadius: 8,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: TextField(
//                 controller: _searchController,
//                 style: GoogleFonts.poppins(
//                   fontSize: isMobile ? 12 : 14,
//                   color: AppColors.textColor,
//                 ),
//                 decoration: InputDecoration(
//                   hintText: 'Rechercher un adhérent...',
//                   hintStyle: GoogleFonts.poppins(
//                     fontSize: isMobile ? 12 : 14,
//                     color: AppColors.secondaryTextColor.withOpacity(0.7),
//                   ),
//                   prefixIcon: Icon(
//                     Icons.search,
//                     color: AppColors.accentColor,
//                     size: 18,
//                   ),
//                   suffixIcon: _searchController.text.isNotEmpty
//                       ? IconButton(
//                           icon: Icon(Icons.clear, color: AppColors.secondaryTextColor, size: 18),
//                           onPressed: () {
//                             _searchController.clear();
//                             setState(() {
//                               _searchQuery = '';
//                               _filterAdherents();
//                             });
//                           },
//                         )
//                       : null,
//                   border: OutlineInputBorder(
//                     borderRadius: BorderRadius.circular(12),
//                     borderSide: BorderSide.none,
//                   ),
//                   contentPadding: EdgeInsets.symmetric(
//                     horizontal: isMobile ? 12 : 16,
//                     vertical: isMobile ? 10 : 12,
//                   ),
//                 ),
//               ),
//             ),
//             const SizedBox(height: 12),
//           ],

//           // Résultats de recherche
//           if (_searchQuery.isNotEmpty && _adherents.isNotEmpty) ...[
//             Container(
//               padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
//               child: Row(
//                 children: [
//                   Icon(
//                     Icons.search_outlined,
//                     size: 16,
//                     color: AppColors.secondaryTextColor,
//                   ),
//                   const SizedBox(width: 4),
//                   Text(
//                     '${_filteredAdherents.length} résultat${_filteredAdherents.length > 1 ? 's' : ''} pour "$_searchQuery"',
//                     style: GoogleFonts.poppins(
//                       fontSize: isMobile ? 11 : 12,
//                       color: AppColors.secondaryTextColor,
//                       fontWeight: FontWeight.w500,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(height: 8),
//           ],

//           // Content
//           Expanded(
//             child: _isLoading
//                 ? Center(
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       children: [
//                         CircularProgressIndicator(
//                           color: AppColors.accentColor,
//                           strokeWidth: 3,
//                         ),
//                         const SizedBox(height: 16),
//                         Text(
//                           'Chargement des adhérents...',
//                           style: GoogleFonts.poppins(
//                             fontSize: isMobile ? 12 : 14,
//                             color: AppColors.secondaryTextColor,
//                           ),
//                         ),
//                       ],
//                     ),
//                   )
//                 : _hasError
//                     ? Center(
//                         child: Column(
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Icon(
//                               Icons.error_outline,
//                               size: 80,
//                               color: AppColors.errorColor.withOpacity(0.7),
//                             ),
//                             const SizedBox(height: 16),
//                             Text(
//                               'Erreur de chargement',
//                               style: GoogleFonts.poppins(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.w600,
//                                 color: AppColors.textColor,
//                               ),
//                             ),
//                             const SizedBox(height: 8),
//                             ElevatedButton(
//                               onPressed: _loadAdherents,
//                               style: ElevatedButton.styleFrom(
//                                 backgroundColor: AppColors.accentColor,
//                                 foregroundColor: Colors.white,
//                               ),
//                               child: Text('Réessayer'),
//                             ),
//                           ],
//                         ),
//                       )
//                     : _adherents.isEmpty
//                         ? Center(
//                             child: Column(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(
//                                   Icons.person_off_outlined,
//                                   size: 80,
//                                   color: AppColors.accentColor.withOpacity(0.7),
//                                 ),
//                                 const SizedBox(height: 16),
//                                 Text(
//                                   'Aucun adhérent dans ce groupe',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textColor,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           )
//                         : _filteredAdherents.isEmpty && _searchQuery.isNotEmpty
//                             ? Center(
//                                 child: Column(
//                                   mainAxisAlignment: MainAxisAlignment.center,
//                                   children: [
//                                     Icon(
//                                       Icons.search_off,
//                                       size: 80,
//                                       color: AppColors.accentColor.withOpacity(0.7),
//                                     ),
//                                     const SizedBox(height: 16),
//                                     Text(
//                                       'Aucun résultat pour "$_searchQuery"',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: 16,
//                                         fontWeight: FontWeight.w600,
//                                         color: AppColors.textColor,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 8),
//                                     TextButton(
//                                       onPressed: () {
//                                         _searchController.clear();
//                                         setState(() {
//                                           _searchQuery = '';
//                                           _filterAdherents();
//                                         });
//                                       },
//                                       child: Text(
//                                         'Voir tous les adhérents',
//                                         style: GoogleFonts.poppins(
//                                           color: AppColors.accentColor,
//                                           fontWeight: FontWeight.w600,
//                                         ),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               )
//                             : RefreshIndicator(
//                                 onRefresh: _loadAdherents,
//                                 color: AppColors.accentColor,
//                                 child: ListView.builder(
//                                   controller: _scrollController,
//                                   physics: const AlwaysScrollableScrollPhysics(),
//                                   padding: EdgeInsets.symmetric(
//                                     horizontal: isMobile ? 12 : 16, 
//                                     vertical: 8
//                                   ),
//                                   itemCount: _filteredAdherents.length,
//                                   itemBuilder: (context, index) {
//                                     final adherent = _filteredAdherents[index];
//                                     final isActive = widget.isSubscriptionActive(adherent);
                                    
//                                     return AnimatedContainer(
//                                       duration: const Duration(milliseconds: 200),
//                                       margin: const EdgeInsets.symmetric(vertical: 6),
//                                       decoration: BoxDecoration(
//                                         color: isActive 
//                                             ? Colors.green.withOpacity(0.05) 
//                                             : AppColors.errorColor.withOpacity(0.05),
//                                         border: Border(
//                                           left: BorderSide(
//                                             color: isActive ? Colors.green : AppColors.errorColor,
//                                             width: 4,
//                                           ),
//                                         ),
//                                         borderRadius: BorderRadius.circular(14),
//                                         boxShadow: [
//                                           BoxShadow(
//                                             color: Colors.black.withOpacity(0.08),
//                                             blurRadius: 8,
//                                             offset: const Offset(0, 3),
//                                           ),
//                                         ],
//                                       ),
//                                       child: Material(
//                                         color: Colors.white,
//                                         borderRadius: BorderRadius.circular(14),
//                                         child: InkWell(
//                                           borderRadius: BorderRadius.circular(14),
//                                           onTap: () {}, // Future interactivity
//                                           child: ListTile(
//                                             contentPadding: EdgeInsets.symmetric(
//                                               horizontal: isMobile ? 12 : 16,
//                                               vertical: isMobile ? 10 : 12,
//                                             ),
//                                             leading: Container(
//                                               padding: const EdgeInsets.all(8),
//                                               decoration: BoxDecoration(
//                                                 color: (isActive ? Colors.green : AppColors.errorColor)
//                                                     .withOpacity(0.1),
//                                                 borderRadius: BorderRadius.circular(8),
//                                               ),
//                                               child: Text(
//                                                 '${index + 1}.',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: isMobile ? 14 : 16,
//                                                   fontWeight: FontWeight.w700,
//                                                   color: isActive ? Colors.green : AppColors.errorColor,
//                                                 ),
//                                               ),
//                                             ),
//                                             title: Text(
//                                               '${adherent['prenom'] ?? ''} ${adherent['nom'] ?? ''}',
//                                               style: GoogleFonts.poppins(
//                                                 fontSize: isMobile ? 14 : 16,
//                                                 fontWeight: FontWeight.w600,
//                                                 color: AppColors.textColor,
//                                               ),
//                                             ),
//                                             subtitle: Column(
//                                               crossAxisAlignment: CrossAxisAlignment.start,
//                                               children: [
//                                                 Text(
//                                                   'Matricule: ${adherent['matricule'] ?? 'Non spécifié'}',
//                                                   style: GoogleFonts.poppins(
//                                                     fontSize: isMobile ? 12 : 13,
//                                                     color: AppColors.secondaryTextColor,
//                                                   ),
//                                                 ),
//                                                 const SizedBox(height: 4),
//                                                 Container(
//                                                   padding: const EdgeInsets.symmetric(
//                                                     horizontal: 8,
//                                                     vertical: 4,
//                                                   ),
//                                                   decoration: BoxDecoration(
//                                                     color: isActive 
//                                                         ? Colors.green.withOpacity(0.1) 
//                                                         : AppColors.errorColor.withOpacity(0.1),
//                                                     borderRadius: BorderRadius.circular(8),
//                                                   ),
//                                                   child: Text(
//                                                     isActive ? 'Actif' : 'Expiré',
//                                                     style: GoogleFonts.poppins(
//                                                       fontSize: isMobile ? 12 : 13,
//                                                       fontWeight: FontWeight.w600,
//                                                       color: isActive ? Colors.green : AppColors.errorColor,
//                                                     ),
//                                                   ),
//                                                 ),
//                                                 const SizedBox(height: 4),
//                                                 Row(
//                                                   children: [
//                                                     Icon(
//                                                       Icons.phone,
//                                                       size: isMobile ? 14 : 16,
//                                                       color: AppColors.secondaryTextColor,
//                                                     ),
//                                                     const SizedBox(width: 4),
//                                                     Text(
//                                                       'Tél: ${adherent['telephone'] ?? 'Non spécifié'}',
//                                                       style: GoogleFonts.poppins(
//                                                         fontSize: isMobile ? 12 : 13,
//                                                         color: AppColors.secondaryTextColor,
//                                                       ),
//                                                     ),
//                                                   ],
//                                                 ),
//                                               ],
//                                             ),
//                                           ),
//                                         ),
//                                       ),
//                                     );
//                                   },
//                                 ),
//                               ),
//           ),
//         ],
//       ),
//     );
//   }}




import 'package:aqa_app/App_Colors.dart';
import 'package:aqa_app/Database_Service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:async';

class GroupManagementPage extends StatefulWidget {
  const GroupManagementPage({super.key});

  @override
  _GroupManagementPageState createState() => _GroupManagementPageState();
}

class _GroupManagementPageState extends State<GroupManagementPage> with TickerProviderStateMixin {
  final DbService _dbService = DbService();
  List<Map<String, dynamic>> _groupes = [];
  List<Map<String, dynamic>> _piscines = [];
  List<Map<String, dynamic>> _coaches = [];
  bool _isLoading = true;
  late AnimationController _fabAnimationController;
  late AnimationController _listAnimationController;

  final List<String> _jours = [
    'Lundi', 'Mardi', 'Mercredi', 'Jeudi', 'Vendredi', 'Samedi', 'Dimanche'
  ];

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _listAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _loadData();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _listAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      _groupes = await _dbService.getAllGroupes();
      _piscines = await _dbService.getAllPiscines();
      _coaches = await _dbService.getAllCoaches();
      setState(() => _isLoading = false);
      _listAnimationController.forward();
      _fabAnimationController.forward();
    } catch (e) {
      setState(() => _isLoading = false);
      _showErrorSnackBar('Erreur lors du chargement : $e');
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(fontSize: 11, fontWeight: FontWeight.w500),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        margin: const EdgeInsets.all(12),
      ),
    );
  }

  bool _isSubscriptionActive(Map<String, dynamic> adherent) {
    final subscription = adherent['subscriptions'];
    if (subscription == null || subscription['endDate'] == null) return false;
    final endDate = subscription['endDate'] is DateTime
        ? subscription['endDate'] as DateTime
        : (subscription['endDate'].toDate() as DateTime);
    return endDate.isAfter(DateTime.now());
  }

  // Méthode optimisée pour charger les adhérents avec pagination
  Future<void> _showOptimizedAdherentsDialog(Map<String, dynamic> groupe) async {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => OptimizedAdherentsDialog(
        groupe: groupe,
        dbService: _dbService,
        isSubscriptionActive: _isSubscriptionActive,
      ),
    );
  }

  void _showAddEditDialog({Map<String, dynamic>? groupe}) {
    final isEditing = groupe != null;
    String? selectedPiscineId = groupe?['piscineId'];
    String? selectedCoachId = groupe?['coachId'];
    String? selectedJour = groupe?['jour'];
    final heureController = TextEditingController(text: groupe?['heure'] ?? '');
    final nombreController = TextEditingController(text: groupe?['nombreMax']?.toString() ?? '10');
    final nomController = TextEditingController(text: groupe?['nom'] ?? '');
    bool generateNom = groupe == null || groupe['nom'] == null;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 600;

          String getGeneratedNom() {
            final piscine = _piscines.firstWhere(
              (p) => p['id'] == selectedPiscineId,
              orElse: () => {'name': 'Piscine'},
            );
            final coach = _coaches.firstWhere(
              (c) => c['id'] == selectedCoachId,
              orElse: () => {'name': 'Coach'},
            );
            return '${piscine['name']} - ${selectedJour ?? 'Jour'} ${heureController.text} - ${coach['name']}';
          }

          if (generateNom) {
            nomController.text = getGeneratedNom();
          }

          return StatefulBuilder(
            builder: (BuildContext context, StateSetter setDialogState) {
              return Container(
                height: MediaQuery.of(context).size.height * 0.8,
                decoration: BoxDecoration(
                  color: AppColors.lightBackgroundColor,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      width: 32,
                      height: 3,
                      decoration: BoxDecoration(
                        color: Colors.grey[300],
                        borderRadius: BorderRadius.circular(1.5),
                      ),
                    ),
                    Container(
                      padding: EdgeInsets.all(isMobile ? 12 : 16),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.accentColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              isEditing ? Icons.edit : Icons.groups_outlined,
                              color: AppColors.accentColor,
                              size: isMobile ? 20 : 22,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  isEditing ? 'Modifier le Groupe' : 'Nouveau Groupe',
                                  style: GoogleFonts.poppins(
                                    fontSize: isMobile ? 16 : 18,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.textColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  isEditing
                                      ? 'Modifiez les détails du groupe'
                                      : 'Créez un nouveau groupe d\'entraînement',
                                  style: GoogleFonts.poppins(
                                    fontSize: isMobile ? 11 : 12,
                                    color: AppColors.secondaryTextColor,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: Icon(Icons.close, color: AppColors.secondaryTextColor, size: 20),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: SingleChildScrollView(
                        padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
                        child: Column(
                          children: [
                            const SizedBox(height: 8),
                            _buildDropdownField(
                              label: 'Piscine',
                              hint: 'Sélectionnez une piscine',
                              icon: Icons.pool_outlined,
                              value: selectedPiscineId,
                              items: _piscines.map((p) => DropdownMenuItem<String>(
                                    value: p['id'],
                                    child: Text(
                                      p['name'],
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(fontSize: isMobile ? 12 : 14),
                                    ),
                                  )).toList(),
                              onChanged: (value) {
                                setDialogState(() {
                                  selectedPiscineId = value;
                                  if (generateNom) nomController.text = getGeneratedNom();
                                });
                              },
                              isRequired: true,
                              isMobile: isMobile,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: _buildDropdownField(
                                    label: 'Jour',
                                    hint: 'Jour',
                                    icon: Icons.calendar_today_outlined,
                                    value: selectedJour,
                                    items: _jours.map((jour) => DropdownMenuItem<String>(
                                          value: jour,
                                          child: Text(
                                            jour,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: isMobile ? 12 : 14),
                                          ),
                                        )).toList(),
                                    onChanged: (value) {
                                      setDialogState(() {
                                        selectedJour = value;
                                        if (generateNom) nomController.text = getGeneratedNom();
                                      });
                                    },
                                    isRequired: true,
                                    isMobile: isMobile,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _buildFormField(
                                    controller: heureController,
                                    label: 'Heure',
                                    hint: '14:30',
                                    icon: Icons.access_time_outlined,
                                    isRequired: true,
                                    isMobile: isMobile,
                                    onChanged: () {
                                      if (generateNom) nomController.text = getGeneratedNom();
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: _buildDropdownField(
                                    label: 'Coach',
                                    hint: 'Sélectionnez un coach',
                                    icon: Icons.person_outline,
                                    value: selectedCoachId,
                                    items: _coaches.map((c) => DropdownMenuItem<String>(
                                          value: c['id'],
                                          child: Text(
                                            c['name'],
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(fontSize: isMobile ? 12 : 14),
                                          ),
                                        )).toList(),
                                    onChanged: (value) {
                                      setDialogState(() {
                                        selectedCoachId = value;
                                        if (generateNom) nomController.text = getGeneratedNom();
                                      });
                                    },
                                    isRequired: true,
                                    isMobile: isMobile,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 1,
                                  child: _buildFormField(
                                    controller: nombreController,
                                    label: 'Capacité ',
                                    hint: '20',
                                    icon: Icons.group_outlined,
                                    keyboardType: TextInputType.number,
                                    isRequired: true,
                                    isMobile: isMobile,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                      LengthLimitingTextInputFormatter(2),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            _buildFormField(
                              controller: nomController,
                              label: 'Nom du groupe',
                              hint: 'Nom personnalisé (optionnel)',
                              icon: Icons.label_outline,
                              helperText: generateNom ? 'Nom généré automatiquement' : 'Nom personnalisé',
                              readOnly: generateNom,
                              isMobile: isMobile,
                            ),
                            const SizedBox(height: 12),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColors.accentColor.withOpacity(0.05),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(color: AppColors.accentColor.withOpacity(0.1)),
                              ),
                              child: CheckboxListTile(
                                title: Text(
                                  'Génération automatique du nom',
                                  style: GoogleFonts.poppins(
                                    fontSize: isMobile ? 12 : 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textColor,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                subtitle: Text(
                                  'Le nom sera créé à partir des informations du groupe',
                                  style: GoogleFonts.poppins(
                                    fontSize: isMobile ? 10 : 11,
                                    color: AppColors.secondaryTextColor,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                value: generateNom,
                                activeColor: AppColors.accentColor,
                                onChanged: (value) {
                                  setDialogState(() {
                                    generateNom = value!;
                                    if (generateNom) nomController.text = getGeneratedNom();
                                  });
                                },
                                dense: true,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => Navigator.pop(context),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(color: AppColors.secondaryTextColor.withOpacity(0.3)),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 14),
                                    ),
                                    child: Text(
                                      'Annuler',
                                      style: GoogleFonts.poppins(
                                        fontSize: isMobile ? 12 : 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.secondaryTextColor,
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  flex: 2,
                                  child: ElevatedButton(
                                    onPressed: () => _handleSaveGroupe(
                                      context,
                                      isEditing,
                                      groupe,
                                      selectedPiscineId,
                                      selectedJour,
                                      heureController,
                                      selectedCoachId,
                                      nombreController,
                                      nomController,
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.accentColor,
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                      padding: EdgeInsets.symmetric(vertical: isMobile ? 12 : 14),
                                    ),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.center,
                                      children: [
                                        Icon(isEditing ? Icons.update : Icons.add, size: 16),
                                        const SizedBox(width: 6),
                                        Text(
                                          isEditing ? 'Mettre à jour' : 'Créer le groupe',
                                          style: GoogleFonts.poppins(
                                            fontSize: isMobile ? 12 : 13,
                                            fontWeight: FontWeight.w600,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 16),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
    ).whenComplete(() {
      heureController.dispose();
      nombreController.dispose();
      nomController.dispose();
    });
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool isRequired = false,
    String? helperText,
    bool readOnly = false,
    VoidCallback? onChanged,
    required bool isMobile,
    List<TextInputFormatter>? inputFormatters,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: GoogleFonts.poppins(
              fontSize: isMobile ? 12 : 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
            children: [
              if (isRequired)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.errorColor),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            readOnly: readOnly,
            inputFormatters: inputFormatters,
            onChanged: onChanged != null ? (_) => onChanged() : null,
            style: GoogleFonts.poppins(
              fontSize: isMobile ? 12 : 14,
              color: readOnly ? AppColors.secondaryTextColor : AppColors.textColor,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.poppins(
                fontSize: isMobile ? 12 : 14,
                color: AppColors.secondaryTextColor.withOpacity(0.7),
              ),
              prefixIcon: Icon(icon, color: AppColors.accentColor, size: 18),
              filled: true,
              fillColor: readOnly ? Colors.grey.withOpacity(0.1) : Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.accentColor, width: 2),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16, vertical: isMobile ? 12 : 14),
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 4),
          Text(
            helperText,
            style: GoogleFonts.poppins(
              fontSize: isMobile ? 10 : 12,
              color: AppColors.secondaryTextColor.withOpacity(0.8),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDropdownField({
    required String label,
    required String hint,
    required IconData icon,
    required String? value,
    required List<DropdownMenuItem<String>> items,
    required ValueChanged<String?> onChanged,
    bool isRequired = false,
    required bool isMobile,
  }) {
    final bool valueExists = value != null && items.any((item) => item.value == value);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: GoogleFonts.poppins(
              fontSize: isMobile ? 12 : 14,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
            children: [
              if (isRequired)
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.errorColor),
                ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: DropdownButtonFormField<String>(
            value: valueExists ? value : null,
            hint: Text(
              hint,
              style: GoogleFonts.poppins(
                fontSize: isMobile ? 12 : 14,
                color: AppColors.secondaryTextColor.withOpacity(0.7),
              ),
            ),
            items: items,
            onChanged: onChanged,
            style: GoogleFonts.poppins(
              fontSize: isMobile ? 12 : 14,
              color: AppColors.textColor,
            ),
            decoration: InputDecoration(
              prefixIcon: Icon(icon, color: AppColors.accentColor, size: 18),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(color: AppColors.accentColor, width: 2),
              ),
              contentPadding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16, vertical: isMobile ? 12 : 14),
            ),
            dropdownColor: Colors.white,
            borderRadius: BorderRadius.circular(10),
            validator: isRequired ? (value) => value == null ? 'Ce champ est requis' : null : null,
          ),
        ),
      ],
    );
  }

  Future<void> _handleSaveGroupe(
    BuildContext context,
    bool isEditing,
    Map<String, dynamic>? groupe,
    String? selectedPiscineId,
    String? selectedJour,
    TextEditingController heureController,
    String? selectedCoachId,
    TextEditingController nombreController,
    TextEditingController nomController,
  ) async {
    if (selectedPiscineId == null ||
        selectedCoachId == null ||
        selectedJour == null ||
        heureController.text.trim().isEmpty ||
        (int.tryParse(nombreController.text) ?? 0) == 0) {
      _showErrorSnackBar('Tous les champs marqués d\'un * sont requis.');
      return;
    }

    final data = {
      'piscineId': selectedPiscineId,
      'jour': selectedJour,
      'heure': heureController.text.trim(),
      'coachId': selectedCoachId,
      'nombreMax': int.parse(nombreController.text),
      'nom': nomController.text.trim().isEmpty ? null : nomController.text.trim(),
    };

    try {
      if (isEditing) {
        await _dbService.updateGroupe(groupe!['id'], data);
        _showSuccessSnackBar('Groupe mis à jour avec succès !');
      } else {
        await _dbService.addGroupe(data);
        _showSuccessSnackBar('Groupe créé avec succès !');
      }
      Navigator.pop(context);
      await _loadData();
    } catch (e) {
      _showErrorSnackBar('Erreur lors de la sauvegarde : $e');
    }
  }

  Future<void> _deleteGroupe(Map<String, dynamic> groupe) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.lightBackgroundColor,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColors.errorColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(Icons.warning_amber, color: AppColors.errorColor, size: 24),
            ),
            const SizedBox(width: 12),
            Text(
              'Attention !',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColors.textColor,
              ),
            ),
          ],
        ),
        content: Text(
          'Cette action supprimera définitivement le groupe "${groupe['nom']}" et toutes les données associées. Êtes-vous sûr de vouloir continuer ?',
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: AppColors.secondaryTextColor,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Annuler',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColors.secondaryTextColor,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorColor,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: Text(
              'Supprimer',
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirm == true) {
      try {
        await _dbService.deleteGroupe(groupe['id']);
        _showSuccessSnackBar('Groupe supprimé avec succès');
        await _loadData();
      } catch (e) {
        _showErrorSnackBar('Erreur lors de la suppression : $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: PreferredSize(
        preferredSize: const Size.fromHeight(80),
        child: Container(
          decoration: BoxDecoration(
            gradient: AppColors.primaryGradient,
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 8, offset: const Offset(0, 2)),
            ],
          ),
          child: AppBar(
            backgroundColor: Colors.transparent,
            elevation: 0,
            centerTitle: false,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                Text(
                  'Gestion des Groupes',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${_groupes.length} groupe${_groupes.length > 1 ? 's' : ''} configuré${_groupes.length > 1 ? 's' : ''}',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w400,
                    color: Colors.white.withOpacity(0.9),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: _fabAnimationController,
        child: FloatingActionButton.extended(
          onPressed: () => _showAddEditDialog(),
          backgroundColor: AppColors.accentColor,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          icon: const Icon(Icons.add, color: Colors.white, size: 20),
          label: Text(
            'Nouveau Groupe',
            style: GoogleFonts.poppins(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: Colors.white,
            ),
          ),
        ),
      ),
      body: _isLoading
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.accentColor, strokeWidth: 3),
                  const SizedBox(height: 16),
                  Text(
                    'Chargement des groupes...',
                    style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadData,
              color: AppColors.accentColor,
              backgroundColor: AppColors.lightBackgroundColor,
              child: _groupes.isEmpty ? _buildEmptyState() : _buildGroupesList(),
            ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.accentColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.groups_outlined,
              size: 80,
              color: AppColors.accentColor.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Aucun groupe configuré',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Commencez par créer votre premier\ngroupe d\'entraînement',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.secondaryTextColor,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGroupesList() {
    return AnimatedBuilder(
      animation: _listAnimationController,
      builder: (context, child) {
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: _groupes.length,
          itemBuilder: (context, index) {
            final groupe = _groupes[index];
            double start = index * 0.1;
            double end = 0.5 + (index * 0.1);
            start = start.clamp(0.0, 1.0);
            end = end.clamp(start, 1.0);
            final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
              CurvedAnimation(
                parent: _listAnimationController,
                curve: Interval(start, end, curve: Curves.easeOutBack),
              ),
            );
            return SlideTransition(
              position: Tween<Offset>(begin: const Offset(1, 0), end: Offset.zero).animate(animation),
              child: FadeTransition(opacity: animation, child: _buildGroupeCard(groupe, index)),
            );
          },
        );
      },
    );
  }

  Widget _buildGroupeCard(Map<String, dynamic> groupe, int index) {
    final piscine = _piscines.firstWhere((p) => p['id'] == groupe['piscineId'], orElse: () => {'name': 'Piscine inconnue'});
    final coach = _coaches.firstWhere((c) => c['id'] == groupe['coachId'], orElse: () => {'name': 'Coach inconnu'});

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.08), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: Material(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showOptimizedAdherentsDialog(groupe),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.accentColor,
                        AppColors.accentColor.withOpacity(0.8),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.accentColor.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Icon(
                    Icons.groups,
                    color: Colors.white,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        groupe['nom'] ?? 'Groupe sans nom',
                        style: GoogleFonts.poppins(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textColor,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        children: [
                          _buildInfoChip(
                            icon: Icons.pool,
                            label: piscine['name'],
                            color: Colors.blue,
                          ),
                          _buildInfoChip(
                            icon: Icons.group,
                            label: '${groupe['nombreMax']} max',
                            color: Colors.orange,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, color: AppColors.secondaryTextColor),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showAddEditDialog(groupe: groupe);
                    } else if (value == 'delete') {
                      _deleteGroupe(groupe);
                    } else if (value == 'view_adherents') {
                      _showOptimizedAdherentsDialog(groupe);
                    }
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          const Icon(Icons.edit, size: 18, color: AppColors.accentColor),
                          const SizedBox(width: 8),
                          Text(
                            'Modifier',
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          const Icon(Icons.delete, size: 18, color: AppColors.errorColor),
                          const SizedBox(width: 8),
                          Text(
                            'Supprimer',
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                    PopupMenuItem(
                      value: 'view_adherents',
                      child: Row(
                        children: [
                          const Icon(Icons.group, size: 18, color: AppColors.accentColor),
                          const SizedBox(width: 8),
                          Text(
                            'Voir les adhérents',
                            style: GoogleFonts.poppins(fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInfoChip({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

// Widget séparé pour la gestion optimisée des adhérents
class OptimizedAdherentsDialog extends StatefulWidget {
  final Map<String, dynamic> groupe;
  final DbService dbService;
  final bool Function(Map<String, dynamic>) isSubscriptionActive;

  const OptimizedAdherentsDialog({
    Key? key,
    required this.groupe,
    required this.dbService,
    required this.isSubscriptionActive,
  }) : super(key: key);

  @override
  _OptimizedAdherentsDialogState createState() => _OptimizedAdherentsDialogState();
}

class _OptimizedAdherentsDialogState extends State<OptimizedAdherentsDialog> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();
  
  List<Map<String, dynamic>> _adherents = [];
  List<Map<String, dynamic>> _filteredAdherents = [];
  bool _isLoading = false;
  bool _hasError = false;
  String _searchQuery = '';
  Timer? _searchTimer;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_onSearchChanged);
    _loadAdherents();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    _searchTimer?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    _searchTimer?.cancel();
    _searchTimer = Timer(const Duration(milliseconds: 300), () {
      if (_searchQuery != _searchController.text) {
        setState(() {
          _searchQuery = _searchController.text.toLowerCase();
          _filterAdherents();
        });
      }
    });
  }

  void _filterAdherents() {
    if (_searchQuery.isEmpty) {
      _filteredAdherents = List.from(_adherents);
    } else {
      _filteredAdherents = _adherents.where((adherent) {
        final nom = (adherent['nom'] ?? '').toLowerCase();
        final prenom = (adherent['prenom'] ?? '').toLowerCase();
        final matricule = (adherent['matricule'] ?? '').toLowerCase();
        final telephone = (adherent['telephone'] ?? '').toLowerCase();
        
        return nom.contains(_searchQuery) ||
               prenom.contains(_searchQuery) ||
               matricule.contains(_searchQuery) ||
               telephone.contains(_searchQuery) ||
               '$prenom $nom'.contains(_searchQuery);
      }).toList();
    }
  }

  Future<void> _loadAdherents() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      // Utilisation de votre méthode existante avec collectionGroup
      final adherents = await widget.dbService.getAdherentsByGroupeId(widget.groupe['id']);
      
      // Tri des adhérents par nom
      adherents.sort((a, b) {
        final aName = '${a['prenom'] ?? ''} ${a['nom'] ?? ''}'.toLowerCase();
        final bName = '${b['prenom'] ?? ''} ${b['nom'] ?? ''}'.toLowerCase();
        return aName.compareTo(bName);
      });

      setState(() {
        _adherents = adherents;
        _filterAdherents();
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _hasError = true;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement: $e'),
            backgroundColor: AppColors.errorColor,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;
    
    return Container(
      height: MediaQuery.of(context).size.height * 0.8,
      decoration: BoxDecoration(
        color: AppColors.lightBackgroundColor,
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(16),
          topRight: Radius.circular(16),
        ),
      ),
      child: Column(
        children: [
          // Handle bar
          Container(
            margin: const EdgeInsets.only(top: 8),
            width: 32,
            height: 3,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(1.5),
            ),
          ),
          
          // Header
          Container(
            padding: EdgeInsets.all(isMobile ? 12 : 16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.accentColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.group,
                    color: AppColors.accentColor,
                    size: isMobile ? 20 : 22,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Adhérents du groupe',
                        style: GoogleFonts.poppins(
                          fontSize: isMobile ? 16 : 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textColor,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        'Groupe: ${widget.groupe['nom']} (${_adherents.length} adhérents)',
                        style: GoogleFonts.poppins(
                          fontSize: isMobile ? 11 : 12,
                          color: AppColors.secondaryTextColor,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: Icon(Icons.close, color: AppColors.secondaryTextColor, size: 20),
                ),
              ],
            ),
          ),

          // Search bar
          if (_adherents.isNotEmpty) ...[
            Container(
              margin: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                style: GoogleFonts.poppins(
                  fontSize: isMobile ? 12 : 14,
                  color: AppColors.textColor,
                ),
                decoration: InputDecoration(
                  hintText: 'Rechercher un adhérent...',
                  hintStyle: GoogleFonts.poppins(
                    fontSize: isMobile ? 12 : 14,
                    color: AppColors.secondaryTextColor.withOpacity(0.7),
                  ),
                  prefixIcon: Icon(
                    Icons.search,
                    color: AppColors.accentColor,
                    size: 18,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: Icon(Icons.clear, color: AppColors.secondaryTextColor, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _searchQuery = '';
                              _filterAdherents();
                            });
                          },
                        )
                      : null,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 12 : 16,
                    vertical: isMobile ? 10 : 12,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Résultats de recherche
          if (_searchQuery.isNotEmpty && _adherents.isNotEmpty) ...[
            Container(
              padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
              child: Row(
                children: [
                  Icon(
                    Icons.search_outlined,
                    size: 16,
                    color: AppColors.secondaryTextColor,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${_filteredAdherents.length} résultat${_filteredAdherents.length > 1 ? 's' : ''} pour "$_searchQuery"',
                    style: GoogleFonts.poppins(
                      fontSize: isMobile ? 11 : 12,
                      color: AppColors.secondaryTextColor,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],

          // Content
          Expanded(
            child: _isLoading
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(
                          color: AppColors.accentColor,
                          strokeWidth: 3,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Chargement des adhérents...',
                          style: GoogleFonts.poppins(
                            fontSize: isMobile ? 12 : 14,
                            color: AppColors.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  )
                : _hasError
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 80,
                              color: AppColors.errorColor.withOpacity(0.7),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Erreur de chargement',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textColor,
                              ),
                            ),
                            const SizedBox(height: 8),
                            ElevatedButton(
                              onPressed: _loadAdherents,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.accentColor,
                                foregroundColor: Colors.white,
                              ),
                              child: Text('Réessayer'),
                            ),
                          ],
                        ),
                      )
                : _adherents.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.person_off_outlined,
                              size: 80,
                              color: AppColors.accentColor.withOpacity(0.7),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Aucun adhérent dans ce groupe',
                              style: GoogleFonts.poppins(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textColor,
                              ),
                            ),
                          ],
                        ),
                      )
                    : _filteredAdherents.isEmpty && _searchQuery.isNotEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.search_off,
                                  size: 80,
                                  color: AppColors.accentColor.withOpacity(0.7),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Aucun résultat pour "$_searchQuery"',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textColor,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                      _filterAdherents();
                                    });
                                  },
                                  child: Text(
                                    'Voir tous les adhérents',
                                    style: GoogleFonts.poppins(
                                      color: AppColors.accentColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadAdherents,
                            color: AppColors.accentColor,
                            child: ListView.builder(
                              controller: _scrollController,
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: EdgeInsets.symmetric(
                                horizontal: isMobile ? 12 : 16, 
                                vertical: 8
                              ),
                              itemCount: _filteredAdherents.length,
                              itemBuilder: (context, index) {
                                final adherent = _filteredAdherents[index];
                                final isActive = widget.isSubscriptionActive(adherent);
                                
                                return AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.symmetric(vertical: 6),
                                  decoration: BoxDecoration(
                                    color: isActive 
                                        ? Colors.green.withOpacity(0.05) 
                                        : AppColors.errorColor.withOpacity(0.05),
                                    border: Border(
                                      left: BorderSide(
                                        color: isActive ? Colors.green : AppColors.errorColor,
                                        width: 4,
                                      ),
                                    ),
                                    borderRadius: BorderRadius.circular(14),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.08),
                                        blurRadius: 8,
                                        offset: const Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(14),
                                      onTap: () {}, // Future interactivity
                                      child: ListTile(
                                        contentPadding: EdgeInsets.symmetric(
                                          horizontal: isMobile ? 12 : 16,
                                          vertical: isMobile ? 10 : 12,
                                        ),
                                        leading: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            color: (isActive ? Colors.green : AppColors.errorColor)
                                                .withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(8),
                                          ),
                                          child: Text(
                                            '${index + 1}.',
                                            style: GoogleFonts.poppins(
                                              fontSize: isMobile ? 14 : 16,
                                              fontWeight: FontWeight.w700,
                                              color: isActive ? Colors.green : AppColors.errorColor,
                                            ),
                                          ),
                                        ),
                                        title: Text(
                                          '${adherent['prenom'] ?? ''} ${adherent['nom'] ?? ''}',
                                          style: GoogleFonts.poppins(
                                            fontSize: isMobile ? 14 : 16,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.textColor,
                                          ),
                                        ),
                                        subtitle: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Matricule: ${adherent['matricule'] ?? 'Non spécifié'}',
                                              style: GoogleFonts.poppins(
                                                fontSize: isMobile ? 12 : 13,
                                                color: AppColors.secondaryTextColor,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: isActive 
                                                    ? Colors.green.withOpacity(0.1) 
                                                    : AppColors.errorColor.withOpacity(0.1),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                isActive ? 'Actif' : 'Expiré',
                                                style: GoogleFonts.poppins(
                                                  fontSize: isMobile ? 12 : 13,
                                                  fontWeight: FontWeight.w600,
                                                  color: isActive ? Colors.green : AppColors.errorColor,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Row(
                                              children: [
                                                Icon(
                                                  Icons.phone,
                                                  size: isMobile ? 14 : 16,
                                                  color: AppColors.secondaryTextColor,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  'Tél: ${adherent['telephone'] ?? 'Non spécifié'}',
                                                  style: GoogleFonts.poppins(
                                                    fontSize: isMobile ? 12 : 13,
                                                    color: AppColors.secondaryTextColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
      )],
      ),
    );
  }}