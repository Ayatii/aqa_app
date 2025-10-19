// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';

// class ManagePhasesPage extends StatefulWidget {
//   const ManagePhasesPage({Key? key}) : super(key: key);

//   @override
//   _ManagePhasesPageState createState() => _ManagePhasesPageState();
// }

// class _ManagePhasesPageState extends State<ManagePhasesPage>
//     with TickerProviderStateMixin {
//   final DbService _dbService = DbService();
//   List<Map<String, dynamic>> _phases = [];
//   bool _isLoading = true;
//   late AnimationController _fabAnimationController;
//   late AnimationController _listAnimationController;

//   @override
//   void initState() {
//     super.initState();
//     _fabAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 300),
//       vsync: this,
//     );
//     _listAnimationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _loadPhases();
//   }

//   @override
//   void dispose() {
//     _fabAnimationController.dispose();
//     _listAnimationController.dispose();
//     super.dispose();
//   }

//   Future<void> _loadPhases() async {
//     setState(() => _isLoading = true);
//     try {
//       final phases = await _dbService.getPhases();
//       setState(() {
//         _phases = phases;
//         _isLoading = false;
//       });
//       _listAnimationController.forward();
//       _fabAnimationController.forward();
//     } catch (e) {
//       setState(() => _isLoading = false);
//       _showErrorSnackBar('Erreur lors du chargement des phases : $e');
//     }
//   }

//   void _showErrorSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.error_outline, color: Colors.white, size: 20),
//             const SizedBox(width: 8),
//             Expanded(
//               child: Text(
//                 message,
//                 style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: AppColors.errorColor,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         margin: const EdgeInsets.all(16),
//       ),
//     );
//   }

//   void _showSuccessSnackBar(String message) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
//             const SizedBox(width: 8),
//             Expanded(
//               child: Text(
//                 message,
//                 style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: Colors.green,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//         margin: const EdgeInsets.all(16),
//       ),
//     );
//   }

//   Future<void> _addOrEditPhase({Map<String, dynamic>? phase}) async {
//     final isEditing = phase != null;
//     final nameController = TextEditingController(text: isEditing ? phase!['nom'] : '');
//     final coefficientController = TextEditingController(
//         text: isEditing ? phase!['coefficient'].toString() : '1');
//     final maxScoreController = TextEditingController(
//         text: isEditing ? phase!['maxScore'].toString() : '3');
//     final competencesController = TextEditingController(
//         text: isEditing ? (phase!['competences'] as List<String>).join(', ') : '');

//     await showModalBottomSheet(
//       context: context,
//       isScrollControlled: true,
//       backgroundColor: Colors.transparent,
//       builder: (context) => Container(
//         height: MediaQuery.of(context).size.height * 0.85,
//         decoration: const BoxDecoration(
//           color: AppColors.lightBackgroundColor,
//           borderRadius: BorderRadius.only(
//             topLeft: Radius.circular(24),
//             topRight: Radius.circular(24),
//           ),
//         ),
//         child: Column(
//           children: [
//             // Handle bar
//             Container(
//               margin: const EdgeInsets.only(top: 12),
//               width: 40,
//               height: 4,
//               decoration: BoxDecoration(
//                 color: Colors.grey[300],
//                 borderRadius: BorderRadius.circular(2),
//               ),
//             ),
//             // Header
//             Container(
//               padding: const EdgeInsets.all(20),
//               child: Row(
//                 children: [
//                   Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: AppColors.accentColor.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: Icon(
//                       isEditing ? Icons.edit : Icons.add_circle_outline,
//                       color: AppColors.accentColor,
//                       size: 24,
//                     ),
//                   ),
//                   const SizedBox(width: 12),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           isEditing ? 'Modifier la Phase' : 'Nouvelle Phase',
//                           style: GoogleFonts.poppins(
//                             fontSize: 20,
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.textColor,
//                           ),
//                         ),
//                         Text(
//                           isEditing ? 'Modifiez les détails de la phase' : 'Ajoutez une nouvelle phase d\'évaluation',
//                           style: GoogleFonts.poppins(
//                             fontSize: 13,
//                             color: AppColors.secondaryTextColor,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   IconButton(
//                     onPressed: () => Navigator.pop(context),
//                     icon: const Icon(Icons.close, color: AppColors.secondaryTextColor),
//                   ),
//                 ],
//               ),
//             ),
//             // Form
//             Expanded(
//               child: SingleChildScrollView(
//                 padding: const EdgeInsets.symmetric(horizontal: 20),
//                 child: Column(
//                   children: [
//                     _buildFormField(
//                       controller: nameController,
//                       label: 'Nom de la phase',
//                       hint: 'ex: Phase d\'évaluation 1',
//                       icon: Icons.label_outline,
//                       isRequired: true,
//                     ),
//                     const SizedBox(height: 20),
//                     Row(
//                       children: [
//                         Expanded(
//                           child: _buildFormField(
//                             controller: coefficientController,
//                             label: 'Coefficient',
//                             hint: '1',
//                             icon: Icons.functions,
//                             keyboardType: TextInputType.number,
//                             isRequired: true,
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           child: _buildFormField(
//                             controller: maxScoreController,
//                             label: 'Score maximum',
//                             hint: '3',
//                             icon: Icons.star_border,
//                             keyboardType: TextInputType.number,
//                             isRequired: true,
//                           ),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 20),
//                     _buildFormField(
//                       controller: competencesController,
//                       label: 'Compétences',
//                       hint: 'Analyse, Synthèse, Communication...',
//                       icon: Icons.psychology_outlined,
//                       maxLines: 3,
//                       isRequired: true,
//                       helperText: 'Séparez les compétences par des virgules',
//                     ),
//                     const SizedBox(height: 40),
//                     // Action buttons
//                     Row(
//                       children: [
//                         Expanded(
//                           child: OutlinedButton(
//                             onPressed: () => Navigator.pop(context),
//                             style: OutlinedButton.styleFrom(
//                               side: BorderSide(color: AppColors.secondaryTextColor.withOpacity(0.3)),
//                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                               padding: const EdgeInsets.symmetric(vertical: 16),
//                             ),
//                             child: Text(
//                               'Annuler',
//                               style: GoogleFonts.poppins(
//                                 fontSize: 14,
//                                 fontWeight: FontWeight.w600,
//                                 color: AppColors.secondaryTextColor,
//                               ),
//                             ),
//                           ),
//                         ),
//                         const SizedBox(width: 12),
//                         Expanded(
//                           flex: 2,
//                           child: ElevatedButton(
//                             onPressed: () => _handleSavePhase(
//                               context,
//                               isEditing,
//                               phase,
//                               nameController,
//                               coefficientController,
//                               maxScoreController,
//                               competencesController,
//                             ),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: AppColors.accentColor,
//                               foregroundColor: Colors.white,
//                               elevation: 3,
//                               shadowColor: AppColors.accentColor.withOpacity(0.3),
//                               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                               padding: const EdgeInsets.symmetric(vertical: 16),
//                             ),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               children: [
//                                 Icon(isEditing ? Icons.update : Icons.add, size: 18),
//                                 const SizedBox(width: 8),
//                                 Text(
//                                   isEditing ? 'Mettre à jour' : 'Créer la phase',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 14,
//                                     fontWeight: FontWeight.w600,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                         ),
//                       ],
//                     ),
//                     SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 20),
//                   ],
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFormField({
//     required TextEditingController controller,
//     required String label,
//     required String hint,
//     required IconData icon,
//     TextInputType? keyboardType,
//     int maxLines = 1,
//     bool isRequired = false,
//     String? helperText,
//   }) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         RichText(
//           text: TextSpan(
//             text: label,
//             style: GoogleFonts.poppins(
//               fontSize: 14,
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
//         const SizedBox(height: 8),
//         Container(
//           decoration: BoxDecoration(
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.05),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: TextField(
//             controller: controller,
//             keyboardType: keyboardType,
//             maxLines: maxLines,
//             style: GoogleFonts.poppins(
//               fontSize: 14,
//               color: AppColors.textColor,
//             ),
//             decoration: InputDecoration(
//               hintText: hint,
//               hintStyle: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: AppColors.secondaryTextColor.withOpacity(0.7),
//               ),
//               prefixIcon: Icon(icon, color: AppColors.accentColor, size: 20),
//               filled: true,
//               fillColor: Colors.white,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide.none,
//               ),
//               enabledBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
//               ),
//               focusedBorder: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(12),
//                 borderSide: BorderSide(color: AppColors.accentColor, width: 2),
//               ),
//               contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
//             ),
//           ),
//         ),
//         if (helperText != null) ...[
//           const SizedBox(height: 4),
//           Text(
//             helperText,
//             style: GoogleFonts.poppins(
//               fontSize: 12,
//               color: AppColors.secondaryTextColor.withOpacity(0.8),
//             ),
//           ),
//         ],
//       ],
//     );
//   }

//   Future<void> _handleSavePhase(
//     BuildContext context,
//     bool isEditing,
//     Map<String, dynamic>? phase,
//     TextEditingController nameController,
//     TextEditingController coefficientController,
//     TextEditingController maxScoreController,
//     TextEditingController competencesController,
//   ) async {
//     if (nameController.text.isEmpty ||
//         coefficientController.text.isEmpty ||
//         maxScoreController.text.isEmpty ||
//         competencesController.text.isEmpty) {
//       _showErrorSnackBar('Tous les champs marqués d\'un * sont requis.');
//       return;
//     }

//     final phaseData = {
//       'nom': nameController.text.trim(),
//       'coefficient': int.tryParse(coefficientController.text) ?? 1,
//       'maxScore': int.tryParse(maxScoreController.text) ?? 3,
//       'competences': competencesController.text
//           .split(',')
//           .map((c) => c.trim().toLowerCase().replaceAll(' ', '_'))
//           .where((c) => c.isNotEmpty)
//           .toList(),
//     };

//     try {
//       setState(() => _isLoading = true);
//       if (isEditing) {
//         await _dbService.updatePhase(phase!['id'], phaseData);
//         _showSuccessSnackBar('Phase mise à jour avec succès !');
//       } else {
//         await _dbService.addPhase({
//           ...phaseData,
//           'id': nameController.text.trim().toLowerCase().replaceAll(' ', '_'),
//         });
//         _showSuccessSnackBar('Phase créée avec succès !');
//       }
//       Navigator.pop(context);
//       await _loadPhases();
//     } catch (e) {
//       _showErrorSnackBar('Erreur : $e');
//     } finally {
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _deletePhase(String phaseId) async {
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
//           'Cette action supprimera définitivement la phase et toutes les données associées. Êtes-vous sûr de vouloir continuer ?',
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
//         await _dbService.deletePhase(phaseId);
//         _showSuccessSnackBar('Phase supprimée avec succès');
//         await _loadPhases();
//       } catch (e) {
//         _showErrorSnackBar('Erreur lors de la suppression : $e');
//       } finally {
//         setState(() => _isLoading = false);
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
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.1),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: AppBar(
//             backgroundColor: Colors.transparent,
//             elevation: 0,
//             centerTitle: false,
//             title: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const SizedBox(height: 8),
//                 Text(
//                   'Phases d\'Évaluation',
//                   style: GoogleFonts.poppins(
//                     fontSize: 20,
//                     fontWeight: FontWeight.w700,
//                     color: Colors.white,
//                   ),
//                 ),
//                 Text(
//                   '${_phases.length} phase${_phases.length > 1 ? 's' : ''} configurée${_phases.length > 1 ? 's' : ''}',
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
//           onPressed: () => _addOrEditPhase(),
//           backgroundColor: AppColors.accentColor,
//           elevation: 4,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           icon: const Icon(Icons.add, color: Colors.white, size: 20),
//           label: Text(
//             'Nouvelle Phase',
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
//                   CircularProgressIndicator(
//                     color: AppColors.accentColor,
//                     strokeWidth: 3,
//                   ),
//                   const SizedBox(height: 16),
//                   Text(
//                     'Chargement des phases...',
//                     style: GoogleFonts.poppins(
//                       fontSize: 14,
//                       color: AppColors.secondaryTextColor,
//                     ),
//                   ),
//                 ],
//               ),
//             )
//           : RefreshIndicator(
//               onRefresh: _loadPhases,
//               color: AppColors.accentColor,
//               backgroundColor: AppColors.lightBackgroundColor,
//               child: _phases.isEmpty
//                   ? _buildEmptyState()
//                   : _buildPhasesList(),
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
//               Icons.assessment_outlined,
//               size: 80,
//               color: AppColors.accentColor.withOpacity(0.7),
//             ),
//           ),
//           const SizedBox(height: 24),
//           Text(
//             'Aucune phase configurée',
//             style: GoogleFonts.poppins(
//               fontSize: 20,
//               fontWeight: FontWeight.w600,
//               color: AppColors.textColor,
//             ),
//           ),
//           const SizedBox(height: 8),
//           Text(
//             'Commencez par créer votre première\nphase d\'évaluation',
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

//   Widget _buildPhasesList() {
//     return AnimatedBuilder(
//       animation: _listAnimationController,
//       builder: (context, child) {
//         return ListView.builder(
//           physics: const BouncingScrollPhysics(),
//           padding: const EdgeInsets.all(16),
//           itemCount: _phases.length,
//           itemBuilder: (context, index) {
//             final phase = _phases[index];
//             final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
//               CurvedAnimation(
//                 parent: _listAnimationController,
//                 curve: Interval(
//                   index * 0.1,
//                   0.5 + (index * 0.1),
//                   curve: Curves.easeOutBack,
//                 ),
//               ),
//             );
            
//             return SlideTransition(
//               position: Tween<Offset>(
//                 begin: const Offset(1, 0),
//                 end: Offset.zero,
//               ).animate(animation),
//               child: FadeTransition(
//                 opacity: animation,
//                 child: _buildPhaseCard(phase, index),
//               ),
//             );
//           },
//         );
//       },
//     );
//   }

//   Widget _buildPhaseCard(Map<String, dynamic> phase, int index) {
//     final competences = phase['competences'] as List<String>;
    
//     return Container(
//       margin: const EdgeInsets.only(bottom: 16),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.08),
//             blurRadius: 12,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Material(
//         borderRadius: BorderRadius.circular(16),
//         color: Colors.white,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(16),
//           onTap: () => _addOrEditPhase(phase: phase),
//           child: Padding(
//             padding: const EdgeInsets.all(20),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(10),
//                       decoration: BoxDecoration(
//                         gradient: LinearGradient(
//                           colors: [
//                             AppColors.accentColor,
//                             AppColors.accentColor.withOpacity(0.8),
//                           ],
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                         ),
//                         borderRadius: BorderRadius.circular(12),
//                       ),
//                       child: Text(
//                         '${index + 1}',
//                         style: GoogleFonts.poppins(
//                           fontSize: 14,
//                           fontWeight: FontWeight.w700,
//                           color: Colors.white,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 16),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Text(
//                             phase['nom'],
//                             style: GoogleFonts.poppins(
//                               fontSize: 15,
//                               fontWeight: FontWeight.w700,
//                               color: AppColors.textColor,
//                             ),
//                           ),
//                           const SizedBox(height: 4),
//                           Row(
//                             children: [
//                               _buildInfoChip(
//                                 icon: Icons.functions,
//                                 label: 'Coeff. ${phase['coefficient']}',
//                                 color: Colors.blue,
//                               ),
//                               const SizedBox(width: 8),
//                               _buildInfoChip(
//                                 icon: Icons.star_border,
//                                 label: 'Max ${phase['maxScore']}',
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
//                           _addOrEditPhase(phase: phase);
//                         } else if (value == 'delete') {
//                           _deletePhase(phase['id']);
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
//                                 style: GoogleFonts.poppins(fontSize: 14),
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
//                                 style: GoogleFonts.poppins(fontSize: 14),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ],
//                 ),
//                 const SizedBox(height: 16),
//                 Text(
//                   'Compétences évaluées',
//                   style: GoogleFonts.poppins(
//                     fontSize: 11,
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.secondaryTextColor,
//                     letterSpacing: 0.5,
//                   ),
//                 ),
//                 const SizedBox(height: 8),
//                 Wrap(
//                   spacing: 8,
//                   runSpacing: 6,
//                   children: competences.map((competence) => Container(
//                     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//                     decoration: BoxDecoration(
//                       color: AppColors.accentColor.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(
//                         color: AppColors.accentColor.withOpacity(0.2),
//                         width: 1,
//                       ),
//                     ),
//                     child: Text(
//                       competence.replaceAll('_', ' ').toUpperCase(),
//                       style: GoogleFonts.poppins(
//                         fontSize: 9,
//                         fontWeight: FontWeight.w600,
//                         color: AppColors.accentColor,
//                         letterSpacing: 0.3,
//                       ),
//                     ),
//                   )).toList(),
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


import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:aqa_app/Database_Service.dart';
import 'package:aqa_app/App_Colors.dart';

class ManagePhasesPage extends StatefulWidget {
  const ManagePhasesPage({Key? key}) : super(key: key);

  @override
  _ManagePhasesPageState createState() => _ManagePhasesPageState();
}

class _ManagePhasesPageState extends State<ManagePhasesPage>
    with TickerProviderStateMixin {
  final DbService _dbService = DbService();
  List<Map<String, dynamic>> _phases = [];
  bool _isLoading = true;
  late AnimationController _fabAnimationController;
  late AnimationController _listAnimationController;

  @override
  void initState() {
    super.initState();
    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _listAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _loadPhases();
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _listAnimationController.dispose();
    super.dispose();
  }

  Future<void> _loadPhases() async {
    setState(() => _isLoading = true);
    try {
      final phases = await _dbService.getPhases();
      if (mounted) {
        setState(() {
          _phases = phases;
          _isLoading = false;
        });
        _listAnimationController.forward();
        _fabAnimationController.forward();
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showErrorSnackBar('Erreur lors du chargement des phases : $e');
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: AppColors.errorColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.check_circle_outline, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.poppins(fontSize: 13, fontWeight: FontWeight.w500),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(16),
      ),
    );
  }

  Future<void> _addOrEditPhase({Map<String, dynamic>? phase}) async {
    final isEditing = phase != null;
    final nameController = TextEditingController(text: isEditing ? phase!['nom'] : '');
    final coefficientController = TextEditingController(text: isEditing ? phase!['coefficient'].toString() : '1');
    final maxScoreController = TextEditingController(text: isEditing ? phase!['maxScore'].toString() : '3');
    final competencesController = TextEditingController(text: isEditing ? (phase!['competences'] as List<String>).join(', ') : '');

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (dialogContext) => Container(
        height: MediaQuery.of(dialogContext).size.height * 0.85,
        decoration: const BoxDecoration(
          color: AppColors.lightBackgroundColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          children: [
            Container(
              margin: const EdgeInsets.only(top: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: AppColors.accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      isEditing ? Icons.edit : Icons.add_circle_outline,
                      color: AppColors.accentColor,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isEditing ? 'Modifier la Phase' : 'Nouvelle Phase',
                          style: GoogleFonts.poppins(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textColor,
                          ),
                        ),
                        Text(
                          isEditing ? 'Modifiez les détails de la phase' : 'Ajoutez une nouvelle phase d\'évaluation',
                          style: GoogleFonts.poppins(
                            fontSize: 13,
                            color: AppColors.secondaryTextColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close, color: AppColors.secondaryTextColor),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    _buildFormField(
                      controller: nameController,
                      label: 'Nom de la phase',
                      hint: 'ex: Phase d\'évaluation 1',
                      icon: Icons.label_outline,
                      isRequired: true,
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _buildFormField(
                            controller: coefficientController,
                            label: 'Coefficient',
                            hint: '1',
                            icon: Icons.numbers_outlined,
                            keyboardType: TextInputType.number,
                            isRequired: true,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildFormField(
                            controller: maxScoreController,
                            label: 'Score max par compétence',
                            hint: '3',
                            icon: Icons.star_outline,
                            keyboardType: TextInputType.number,
                            isRequired: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _buildFormField(
                      controller: competencesController,
                      label: 'Compétences (séparées par virgule)',
                      hint: 'ex: nage_ventrale, respiration, plongeon',
                      icon: Icons.checklist_outlined,
                      isRequired: true,
                      isMultiline: true,
                    ),
                    const SizedBox(height: 32),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () => Navigator.pop(dialogContext),
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(color: AppColors.secondaryTextColor.withOpacity(0.3)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Text(
                              'Annuler',
                              style: GoogleFonts.poppins(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: AppColors.secondaryTextColor,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton(
                            onPressed: () => _handleSave(
                              dialogContext,
                              isEditing,
                              phase,
                              nameController,
                              coefficientController,
                              maxScoreController,
                              competencesController,
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accentColor,
                              foregroundColor: Colors.white,
                              elevation: 2,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(isEditing ? Icons.update : Icons.add, size: 18),
                                const SizedBox(width: 8),
                                Text(
                                  isEditing ? 'Mettre à jour' : 'Créer la phase',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: MediaQuery.of(dialogContext).viewInsets.bottom + 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ).whenComplete(() {
      nameController.dispose();
      coefficientController.dispose();
      maxScoreController.dispose();
      competencesController.dispose();
    });
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isRequired = false,
    TextInputType keyboardType = TextInputType.text,
    bool isMultiline = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: GoogleFonts.poppins(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
            children: [
              if (isRequired)
                const TextSpan(
                  text: ' *',
                  style: TextStyle(color: AppColors.errorColor),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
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
            controller: controller,
            keyboardType: keyboardType,
            maxLines: isMultiline ? null : 1,
            minLines: isMultiline ? 3 : 1,
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: AppColors.textColor,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.poppins(
                fontSize: 14,
                color: AppColors.secondaryTextColor.withOpacity(0.7),
              ),
              prefixIcon: Icon(icon, color: AppColors.accentColor, size: 20),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.withOpacity(0.2)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.accentColor, width: 2),
              ),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleSave(
    BuildContext dialogContext,
    bool isEditing,
    Map<String, dynamic>? phase,
    TextEditingController nameController,
    TextEditingController coefficientController,
    TextEditingController maxScoreController,
    TextEditingController competencesController,
  ) async {
    if (nameController.text.trim().isEmpty ||
        coefficientController.text.trim().isEmpty ||
        maxScoreController.text.trim().isEmpty ||
        competencesController.text.trim().isEmpty) {
      _showErrorSnackBar('Tous les champs sont requis.');
      return;
    }

    final competences = competencesController.text.split(',').map((c) => c.trim().toLowerCase()).toList();

    final data = {
      'nom': nameController.text.trim(),
      'coefficient': int.parse(coefficientController.text),
      'maxScore': int.parse(maxScoreController.text),
      'competences': competences,
    };

    try {
      if (isEditing) {
        await _dbService.updatePhase(phase!['id'], data);
        _showSuccessSnackBar('Phase mise à jour avec succès !');
      } else {
        await _dbService.addPhase(data);
        _showSuccessSnackBar('Phase créée avec succès !');
      }
      Navigator.pop(dialogContext);
      await _loadPhases();
    } catch (e) {
      _showErrorSnackBar('Erreur lors de la sauvegarde : $e');
    }
  }

  Future<void> _deletePhase(String id) async {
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
          'Cette action supprimera définitivement cette phase et toutes les données associées. Êtes-vous sûr de vouloir continuer ?',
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
        await _dbService.deletePhase(id);
        _showSuccessSnackBar('Phase supprimée avec succès');
        await _loadPhases();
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
                  'Gestion des Phases',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                Text(
                  '${_phases.length} phase${_phases.length > 1 ? 's' : ''} configurée${_phases.length > 1 ? 's' : ''}',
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
          onPressed: () => _addOrEditPhase(),
          backgroundColor: AppColors.accentColor,
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          icon: const Icon(Icons.add, color: Colors.white, size: 20),
          label: Text(
            'Nouvelle Phase',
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
                    'Chargement des phases...',
                    style: GoogleFonts.poppins(fontSize: 14, color: AppColors.secondaryTextColor),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: _loadPhases,
              color: AppColors.accentColor,
              backgroundColor: AppColors.lightBackgroundColor,
              child: _phases.isEmpty ? _buildEmptyState() : _buildPhasesList(),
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
              Icons.book_outlined,
              size: 80,
              color: AppColors.accentColor.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Aucune phase configurée',
            style: GoogleFonts.poppins(
              fontSize: 20,
              fontWeight: FontWeight.w600,
              color: AppColors.textColor,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Commencez par créer votre première\nphase d\'évaluation',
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

  Widget _buildPhasesList() {
    return AnimatedBuilder(
      animation: _listAnimationController,
      builder: (context, child) {
        return ListView.builder(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(16),
          itemCount: _phases.length,
          itemBuilder: (context, index) {
            final phase = _phases[index];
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
              child: FadeTransition(opacity: animation, child: _buildPhaseCard(phase, index)),
            );
          },
        );
      },
    );
  }

  Widget _buildPhaseCard(Map<String, dynamic> phase, int index) {
    final competences = phase['competences'] as List<String>;
    
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        borderRadius: BorderRadius.circular(16),
        color: Colors.white,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _addOrEditPhase(phase: phase),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.accentColor,
                            AppColors.accentColor.withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${index + 1}',
                        style: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            phase['nom'],
                            style: GoogleFonts.poppins(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              _buildInfoChip(
                                icon: Icons.functions,
                                label: 'Coeff. ${phase['coefficient']}',
                                color: Colors.blue,
                              ),
                              const SizedBox(width: 8),
                              _buildInfoChip(
                                icon: Icons.star_border,
                                label: 'Max ${phase['maxScore']}',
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
                          _addOrEditPhase(phase: phase);
                        } else if (value == 'delete') {
                          _deletePhase(phase['id']);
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
                                style: GoogleFonts.poppins(fontSize: 14),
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
                                style: GoogleFonts.poppins(fontSize: 14),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(
                  'Compétences évaluées',
                  style: GoogleFonts.poppins(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.secondaryTextColor,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: competences.map((competence) => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accentColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: AppColors.accentColor.withOpacity(0.2),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      competence.replaceAll('_', ' ').toUpperCase(),
                      style: GoogleFonts.poppins(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: AppColors.accentColor,
                        letterSpacing: 0.3,
                      ),
                    ),
                  )).toList(),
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