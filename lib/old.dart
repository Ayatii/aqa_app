

//   Widget _buildSeanceCard(Map<String, dynamic> seance, int index) {
//     final isPresent = seance['assiduite'] == 'Présent';
//     final date = (seance['date'] as Timestamp).toDate();
//     final competences = seance['competences'] as Map<String, dynamic>? ?? {};
//     final distanceNagee = seance['distanceNagee']?.toString() ?? 'Non spécifiée';
//     final observation = seance['observation'] ?? 'Aucune';
//     final coach = seance['coach'] ?? 'Non spécifié';
//     final weightedScore = _calculateWeightedScore(seance);
//     final phase = seance['phase'] as String? ?? 'Non spécifiée';
//     final phaseData = _phases.firstWhere(
//       (p) => p['nom'] == phase,
//       orElse: () => <String, Object>{'maxScore': 3, 'coefficient': 1},
//     );
//     final coefficient = phaseData['coefficient'] ?? 1;
//     final maxScore = phaseData['maxScore'] ?? 3;
//     final screenWidth = MediaQuery.of(context).size.width;
//     return AnimatedContainer(
//       key: ValueKey(seance['id']),
//       duration: const Duration(milliseconds: 300),
//       margin: EdgeInsets.symmetric(vertical: screenWidth < 360 ? 4 : 8),
//       width: double.infinity, // Ensure card takes full width
//       child: Card(
//         elevation: 2,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         child: Container(
//           padding: EdgeInsets.all(screenWidth < 360 ? 8 : 12),
//           decoration: BoxDecoration(
//             gradient: AppColors.accentGradient,
//             borderRadius: BorderRadius.circular(12),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.shadowColor.withOpacity(0.3),
//                 blurRadius: 4,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: ExpansionTile(
//             tilePadding: EdgeInsets.zero,
//             collapsedBackgroundColor: Colors.transparent,
//             backgroundColor: Colors.transparent,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             title: Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Expanded(
//                   flex: 3,
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
// Text(
//   'Séance ${_seances.length - index}',
//   style: GoogleFonts.poppins(
//     fontSize: screenWidth < 360 ? 10 : 12,
//     fontWeight: FontWeight.w600,
//     color: const Color.fromARGB(255, 13, 13, 14),
//   ),
// ),
//                       Text(
//                         DateFormat('EEEE dd ', 'fr_FR').format(date).capitalize() ?? DateFormat('EEEE dd ', 'fr_FR').format(date),
//                         style: GoogleFonts.poppins(
//                           fontSize: screenWidth < 360 ? 10 : 12,
//                           fontWeight: FontWeight.bold,
//                           color: AppColors.textColor,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Expanded(
//                   flex: 1,
//                   child: Container(
//                     padding: EdgeInsets.symmetric(horizontal: screenWidth < 360 ? 4 : 6, vertical: screenWidth < 360 ? 1 : 2),
//                     decoration: BoxDecoration(
//                       color: isPresent ? AppColors.successColor.withOpacity(0.2) : AppColors.errorColor.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(8),
//                       border: Border.all(
//                         color: isPresent ? AppColors.successColor : AppColors.errorColor,
//                         width: 1,
//                       ),
//                     ),
//                     child: Text(
//                       seance['assiduite'],
//                       style: GoogleFonts.poppins(
//                         fontSize: screenWidth < 360 ? 8 : 9,
//                         color: isPresent ? AppColors.successColor : AppColors.errorColor,
//                         fontWeight: FontWeight.bold,
//                       ),
//                       textAlign: TextAlign.center,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//             children: [
//               Padding(
//                 padding: EdgeInsets.all(screenWidth < 360 ? 6 : 8),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     AppUtils.buildInfoRow(Icons.calendar_today, 'Date', DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(date), fontSize: screenWidth < 360 ? 10 : 11),
//                     AppUtils.buildInfoRow(Icons.check_circle, 'Assiduité', seance['assiduite'], fontSize: screenWidth < 360 ? 10 : 11),
//                     if (isPresent) ...[
//                       AppUtils.buildInfoRow(Icons.category, 'Phase', phase, fontSize: screenWidth < 360 ? 10 : 11),
//                       if (competences.isNotEmpty) ...[
//                         SizedBox(height: screenWidth < 360 ? 4 : 6),
//                         Text(
//                           'Notes des compétences:',
//                           style: GoogleFonts.poppins(
//                             fontWeight: FontWeight.w600,
//                             fontSize: screenWidth < 360 ? 10 : 12,
//                             color: AppColors.textColor,
//                           ),
//                         ),
//                         SizedBox(height: screenWidth < 360 ? 2 : 4),
//                         ...competences.entries.map((entry) {
//                           final parts = (entry.value as String?)?.split('/') ?? ['0', maxScore.toString()];
//                           final current = int.tryParse(parts[0]) ?? 0;
//                           return Padding(
//                             padding: const EdgeInsets.only(bottom: 4),
//                             child: Row(
//                               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                               children: [
//                                 Expanded(
//                                   flex: 3,
//                                   child: Text(
//                                     (entry.key.replaceAll('_', ' ').capitalize() ?? entry.key.replaceAll('_', ' ')),
//                                     style: GoogleFonts.poppins(
//                                       fontSize: screenWidth < 360 ? 10 : 11,
//                                       color: AppColors.textColor,
//                                     ),
//                                   ),
//                                 ),
//                                 Expanded(
//                                   flex: 1,
//                                   child: Text(
//                                     '${current}/${maxScore}',
//                                     style: GoogleFonts.poppins(
//                                       fontSize: screenWidth < 360 ? 10 : 11,
//                                       fontWeight: FontWeight.bold,
//                                       color: AppColors.textColor,
//                                     ),
//                                     textAlign: TextAlign.right,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           );
//                         }),
//                       ],
//                       AppUtils.buildInfoRow(Icons.note, 'Observation', observation, fontSize: screenWidth < 360 ? 10 : 11),
//                       AppUtils.buildInfoRow(Icons.person, 'Coach', coach, fontSize: screenWidth < 360 ? 10 : 11),
//                       AppUtils.buildInfoRow(Icons.pool, 'Distance Nagée (m)', distanceNagee, fontSize: screenWidth < 360 ? 10 : 11),
//                       AppUtils.buildInfoRow(Icons.trending_up, 'Coefficient', coefficient.toString(), fontSize: screenWidth < 360 ? 10 : 11),
//                       AppUtils.buildInfoRow(Icons.score, 'Score', weightedScore.toString(), fontSize: screenWidth < 360 ? 10 : 11),
//                     ],
//                     Padding(
//                       padding: EdgeInsets.only(top: screenWidth < 360 ? 6 : 8),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           _buildActionButton(Icons.edit, AppColors.accentColor, () => _addOrEditSeance(seance: seance)),
//                           SizedBox(width: screenWidth < 360 ? 2 : 4),
//                           _buildActionButton(Icons.delete, AppColors.errorColor, () => _deleteSeance(seance['id'])),
//                           SizedBox(width: screenWidth < 360 ? 2 : 4),
//                           _buildActionButton(Icons.picture_as_pdf, AppColors.accentColor, () async {
//                             try {
//                               if (mounted) setState(() => _isLoading = true);
//                               final pdfData = await _generateSeanceDetailPdf(seance);
//                               await Printing.layoutPdf(
//                                 onLayout: (_) => pdfData,
//                                 name: 'seance_${seance['id']}.pdf',
//                               );
//                             } catch (e) {
//                               if (mounted) {
//                                 ScaffoldMessenger.of(context).showSnackBar(
//                                   SnackBar(content: Text('Erreur lors de la génération du PDF : $e')),
//                                 );
//                               }
//                             } finally {
//                               if (mounted) setState(() => _isLoading = false);
//                             }
//                           }),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }






//   Widget _buildSeanceCard(Map<String, dynamic> seance, int index) {
//   final isPresent = seance['assiduite'] == 'Présent';
//   final date = (seance['date'] as Timestamp).toDate();
//   final competences = seance['competences'] as Map<String, dynamic>? ?? {};
//   final distanceNagee = seance['distanceNagee']?.toString() ?? 'Non spécifiée';
//   final observation = seance['observation'] ?? 'Aucune';
//   final coach = seance['coach'] ?? 'Non spécifié';
//   final weightedScore = _calculateWeightedScore(seance);
//   final phase = seance['phase'] as String? ?? 'Non spécifiée';
//   final phaseData = _phases.firstWhere(
//     (p) => p['nom'] == phase,
//     orElse: () => <String, Object>{'maxScore': 3, 'coefficient': 1},
//   );
//   final coefficient = phaseData['coefficient'] ?? 1;
//   final maxScore = phaseData['maxScore'] ?? 3;
//   final screenWidth = MediaQuery.of(context).size.width;

//   return AnimatedContainer(
//     key: ValueKey(seance['id']),
//     duration: const Duration(milliseconds: 300),
//     margin: EdgeInsets.symmetric(vertical: screenWidth < 360 ? 4 : 8),
//     width: double.infinity,
//     child: Card(
//       elevation: 4, // Increased elevation for a report card shadow effect
//       shape: RoundedRectangleBorder(
//         borderRadius: BorderRadius.circular(8), // Slightly tighter radius for a formal look
//         side: BorderSide(color: Colors.grey.shade300, width: 1), // Subtle border
//       ),
//       child: Container(
//         padding: EdgeInsets.all(screenWidth < 360 ? 8 : 12),
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [
//               Colors.grey.shade200, // Light grey
//               Colors.grey.shade400, // Darker grey for gradient
//             ],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           borderRadius: BorderRadius.circular(8),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.grey.shade500.withOpacity(0.2),
//               blurRadius: 6,
//               offset: const Offset(0, 3),
//             ),
//           ],
//         ),
//         child: ExpansionTile(
//           tilePadding: EdgeInsets.symmetric(horizontal: screenWidth < 360 ? 8 : 12),
//           collapsedBackgroundColor: Colors.transparent,
//           backgroundColor: Colors.transparent,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//           collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
//           title: Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Expanded(
//                 flex: 3,
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
// Text(
//   'Séance ${_seances.length - index}',
//   style: GoogleFonts.poppins(
//     fontSize: screenWidth < 360 ? 10 : 12,
//     fontWeight: FontWeight.w600,
//     color: AppColors.secondaryTextColor,
//   ),
// ),

//                     Text(
//                       DateFormat('EEEE dd MMMM yyyy', 'fr_FR').format(date).capitalize(),
//                       style: GoogleFonts.poppins(
//                         fontSize: screenWidth < 360 ? 10 : 12,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.textColor,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//               Expanded(
//                 flex: 1,
//                 child: Container(
//                   padding: EdgeInsets.symmetric(
//                     horizontal: screenWidth < 360 ? 4 : 6,
//                     vertical: screenWidth < 360 ? 1 : 2,
//                   ),
//                   decoration: BoxDecoration(
//                     color: isPresent ? AppColors.successColor.withOpacity(0.2) : AppColors.errorColor.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(8),
//                     border: Border.all(
//                       color: isPresent ? AppColors.successColor : AppColors.errorColor,
//                       width: 1,
//                     ),
//                   ),
//                   child: Text(
//                     seance['assiduite'],
//                     style: GoogleFonts.poppins(
//                       fontSize: screenWidth < 360 ? 8 : 9,
//                       color: isPresent ? AppColors.successColor : AppColors.errorColor,
//                       fontWeight: FontWeight.bold,
//                     ),
//                     textAlign: TextAlign.center,
//                   ),
//                 ),
//               ),
//             ],
//           ),
//           children: [
//             Container(
//               padding: EdgeInsets.all(screenWidth < 360 ? 6 : 8),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.9), // Slight transparency for contrast
//                 borderRadius: BorderRadius.circular(8),
//                 border: Border.all(color: Colors.grey.shade300, width: 0.5),
//               ),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   // Table-like layout for report card style
//                   Table(
//                     border: TableBorder(
//                       horizontalInside: BorderSide(color: Colors.grey.shade300, width: 0.5),
//                       verticalInside: BorderSide(color: Colors.grey.shade300, width: 0.5),
//                       top: BorderSide(color: Colors.grey.shade300, width: 0.5),
//                       bottom: BorderSide(color: Colors.grey.shade300, width: 0.5),
//                       left: BorderSide(color: Colors.grey.shade300, width: 0.5),
//                       right: BorderSide(color: Colors.grey.shade300, width: 0.5),
//                     ),
//                     columnWidths: {
//                       0: const FlexColumnWidth(2),
//                       1: const FlexColumnWidth(3),
//                     },
//                     children: [
//                       TableRow(
//                         decoration: BoxDecoration(color: Colors.grey.shade100),
//                         children: [
//                           _buildTableCell('Date', screenWidth, isHeader: true),
//                           _buildTableCell(
//                             DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(date),
//                             screenWidth,
//                           ),
//                         ],
//                       ),
//                       TableRow(
//                         children: [
//                           _buildTableCell('Assiduité', screenWidth, isHeader: true),
//                           _buildTableCell(seance['assiduite'], screenWidth),
//                         ],
//                       ),
//                       if (isPresent) ...[
//                         TableRow(
//                           decoration: BoxDecoration(color: Colors.grey.shade100),
//                           children: [
//                             _buildTableCell('Phase', screenWidth, isHeader: true),
//                             _buildTableCell(phase, screenWidth),
//                           ],
//                         ),
//                         if (competences.isNotEmpty) ...[
//                           TableRow(
//                             children: [
//                               _buildTableCell(
//                                 'Notes des compétences',
//                                 screenWidth,
//                                 isHeader: true,
//                                 span: true,
//                               ),
//                               _buildTableCell('', screenWidth),
//                             ],
//                           ),
//                           ...competences.entries.map((entry) {
//                             final parts = (entry.value as String?)?.split('/') ?? ['0', maxScore.toString()];
//                             final current = int.tryParse(parts[0]) ?? 0;
//                             return TableRow(
//                               decoration: BoxDecoration(color: Colors.grey.shade50),
//                               children: [
//                                 _buildTableCell(
//                                   entry.key.replaceAll('_', ' ').capitalize(),
//                                   screenWidth,
//                                 ),
//                                 _buildTableCell('$current/$maxScore', screenWidth, align: TextAlign.right),
//                               ],
//                             );
//                           }),
//                         ],
//                         TableRow(
//                           decoration: BoxDecoration(color: Colors.grey.shade100),
//                           children: [
//                             _buildTableCell('Observation', screenWidth, isHeader: true),
//                             _buildTableCell(observation, screenWidth),
//                           ],
//                         ),
//                         TableRow(
//                           children: [
//                             _buildTableCell('Coach', screenWidth, isHeader: true),
//                             _buildTableCell(coach, screenWidth),
//                           ],
//                         ),
//                         TableRow(
//                           decoration: BoxDecoration(color: Colors.grey.shade100),
//                           children: [
//                             _buildTableCell('Distance Nagée (m)', screenWidth, isHeader: true),
//                             _buildTableCell(distanceNagee, screenWidth),
//                           ],
//                         ),
//                         TableRow(
//                           children: [
//                             _buildTableCell('Coefficient', screenWidth, isHeader: true),
//                             _buildTableCell(coefficient.toString(), screenWidth),
//                           ],
//                         ),
//                         TableRow(
//                           decoration: BoxDecoration(color: Colors.grey.shade100),
//                           children: [
//                             _buildTableCell('Score', screenWidth, isHeader: true),
//                             _buildTableCell(weightedScore.toString(), screenWidth),
//                           ],
//                         ),
//                       ],
//                     ],
//                   ),
//                   Padding(
//                     padding: EdgeInsets.only(top: screenWidth < 360 ? 6 : 8),
//                     child: Row(
//                       mainAxisAlignment: MainAxisAlignment.end,
//                       children: [
//                         _buildActionButton(Icons.edit, AppColors.accentColor, () => _addOrEditSeance(seance: seance)),
//                         SizedBox(width: screenWidth < 360 ? 2 : 4),
//                         _buildActionButton(Icons.delete, AppColors.errorColor, () => _deleteSeance(seance['id'])),
//                         SizedBox(width: screenWidth < 360 ? 2 : 4),
//                         _buildActionButton(Icons.picture_as_pdf, AppColors.accentColor, () async {
//                           try {
//                             if (mounted) setState(() => _isLoading = true);
//                             final pdfData = await _generateSeanceDetailPdf(seance);
//                             await Printing.layoutPdf(
//                               onLayout: (_) => pdfData,
//                               name: 'seance_${seance['id']}.pdf',
//                             );
//                           } catch (e) {
//                             if (mounted) {
//                               ScaffoldMessenger.of(context).showSnackBar(
//                                 SnackBar(content: Text('Erreur lors de la génération du PDF : $e')),
//                               );
//                             }
//                           } finally {
//                             if (mounted) setState(() => _isLoading = false);
//                           }
//                         }),
//                       ],
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     ),
//   );
// }

// Widget _buildTableCell(String text, double screenWidth, {bool isHeader = false, bool span = false, TextAlign align = TextAlign.left}) {
//   return Padding(
//     padding: EdgeInsets.all(screenWidth < 360 ? 4 : 6),
//     child: Text(
//       text,
//       style: GoogleFonts.poppins(
//         fontSize: screenWidth < 360 ? 10 : 11,
//         fontWeight: isHeader ? FontWeight.w600 : FontWeight.normal,
//         color: isHeader ? AppColors.textColor : AppColors.secondaryTextColor,
//       ),
//       textAlign: align,
//     ),
//   );
// }

////////////////////////////////////////////// -------------------
///
///
///
///
///
///
///
///





// class AddEditSeancePage extends StatefulWidget {
//   final String adherentId;
//   final String subscriptionId;
//   final Map<String, dynamic>? seance;
//   final List<Map<String, dynamic>> phases;

//   const AddEditSeancePage({
//     super.key,
//     required this.adherentId,
//     required this.subscriptionId,
//     this.seance,
//     required this.phases,
//   });

//   @override
//   _AddEditSeancePageState createState() => _AddEditSeancePageState();
// }

// class _AddEditSeancePageState extends State<AddEditSeancePage> {
//   final _formKey = GlobalKey<FormState>();
//   final DbService _dbService = DbService();
//   late DateTime _selectedDate;
//   late String _assiduite;
//   String? _selectedPhase;
//   late TextEditingController _distanceController;
//   late TextEditingController _observationController;
//   late TextEditingController _coachController;
//   late Map<String, double> _competencesScores;
//   late int _maxScore;
//   bool _isLoading = false;

//   @override
//   void initState() {
//     super.initState();
//     final isEditing = widget.seance != null;
//     _selectedDate = isEditing
//         ? (widget.seance!['date'] as Timestamp).toDate()
//         : tz.TZDateTime.now(tz.getLocation('Europe/Paris'));
//     _assiduite = isEditing ? widget.seance!['assiduite'] : 'Présent';
//     _selectedPhase = isEditing
//         ? widget.seance!['phase']
//         : widget.phases.isNotEmpty
//             ? widget.phases[0]['nom']
//             : null;
//     _distanceController = TextEditingController(
//         text: isEditing ? widget.seance!['distanceNagee']?.toString() ?? '' : '');
//     _observationController = TextEditingController(
//         text: isEditing ? widget.seance!['observation'] ?? '' : '');
//     _coachController = TextEditingController(
//         text: isEditing ? widget.seance!['coach'] ?? '' : '');
//     _updateCompetences(_selectedPhase);
//   }

//   void _updateCompetences(String? newPhase) {
//     if (newPhase == null || widget.phases.isEmpty) {
//       setState(() {
//         _maxScore = 3;
//         _competencesScores = {};
//       });
//       return;
//     }
//     final phaseData = widget.phases.firstWhere(
//       (p) => p['nom'] == newPhase,
//       orElse: () => <String, Object>{'competences': [], 'maxScore': 3},
//     );
//     setState(() {
//       _selectedPhase = newPhase;
//       _maxScore = phaseData['maxScore'] ?? 3;
//       _competencesScores = {};
//       final competencesList = phaseData['competences'] as List<dynamic>? ?? [];
//       for (var competence in competencesList) {
//         _competencesScores[competence] = widget.seance != null &&
//                 widget.seance!['competences'] != null &&
//                 (widget.seance!['competences'] as Map<String, dynamic>).containsKey(competence)
//             ? double.parse((widget.seance!['competences'] as Map<String, dynamic>)[competence].split('/')[0])
//             : 0.0;
//       }
//     });
//   }

//   Future<void> _selectDateTime(BuildContext context) async {
//     final DateTime? pickedDate = await showDatePicker(
//       context: context,
//       initialDate: _selectedDate,
//       firstDate: DateTime(2000),
//       lastDate: DateTime(2100),
//       locale: const Locale('fr', 'FR'),
//     );
//     if (pickedDate != null) {
//       final TimeOfDay? pickedTime = await showTimePicker(
//         context: context,
//         initialTime: TimeOfDay.fromDateTime(_selectedDate),
//       );
//       if (pickedTime != null && mounted) {
//         setState(() {
//           _selectedDate = DateTime(
//             pickedDate.year,
//             pickedDate.month,
//             pickedDate.day,
//             pickedTime.hour,
//             pickedTime.minute,
//           );
//         });
//       }
//     }
//   }

//   Future<void> _saveSeance() async {
//     if (!_formKey.currentState!.validate()) return;
//     if (_selectedPhase == null) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Veuillez sélectionner une phase.')),
//         );
//       }
//       return;
//     }
//     if (_assiduite == 'Présent' && _competencesScores.values.every((score) => score == 0.0)) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Veuillez attribuer au moins une note pour les compétences.')),
//         );
//       }
//       return;
//     }
//     try {
//       if (mounted) setState(() => _isLoading = true);
//       final seanceData = {
//         'date': Timestamp.fromDate(_selectedDate),
//         'assiduite': _assiduite,
//         'phase': _selectedPhase,
//         'distanceNagee': int.tryParse(_distanceController.text) ?? 0,
//         'observation': _observationController.text.trim(),
//         'coach': _coachController.text.trim(),
//         'competences': _assiduite == 'Présent'
//             ? {
//                 for (var entry in _competencesScores.entries)
//                   entry.key: '${entry.value.toInt()}/$_maxScore'
//               }
//             : {},
//       };
//       if (widget.seance != null) {
//         await _dbService.updateSeance(
//           widget.adherentId,
//           widget.subscriptionId,
//           widget.seance!['id'],
//           seanceData,
//         );
//       } else {
//         await _dbService.insertSeance(
//           widget.adherentId,
//           widget.subscriptionId,
//           seanceData,
//         );
//       }
//       if (mounted) {
//         Navigator.pop(context, true);
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(content: Text('Erreur lors de la sauvegarde : $e')),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final competencesList = _selectedPhase != null
//         ? (widget.phases.firstWhere(
//             (p) => p['nom'] == _selectedPhase,
//             orElse: () => <String, Object>{'competences': [], 'maxScore': 3},
//           )['competences'] as List<dynamic>? ?? [])
//         : [];

//     return Scaffold(
//       appBar: AppBar(
//         flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
//         title: Text(
//           widget.seance != null ? 'Modifier Séance' : 'Ajouter Séance',
//           style: GoogleFonts.poppins(
//             fontSize: screenWidth < 360 ? 16 : 18,
//             fontWeight: FontWeight.bold,
//             color: AppColors.white,
//           ),
//         ),
//         centerTitle: true,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//           : Padding(
//               padding: EdgeInsets.all(screenWidth < 360 ? 8 : 12),
//               child: Form(
//                 key: _formKey,
//                 child: SingleChildScrollView(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       TextFormField(
//                         readOnly: true,
//                         decoration: InputDecoration(
//                           labelText: 'Date et Heure',
//                           labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: screenWidth < 360 ? 10 : 12),
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                           suffixIcon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: screenWidth < 360 ? 18 : 20),
//                         ),
//                         controller: TextEditingController(
//                           text: DateFormat('dd/MM/yyyy HH:mm', 'fr_FR').format(_selectedDate),
//                         ),
//                         onTap: () => _selectDateTime(context),
//                         validator: (value) {
//                           if (value == null || value.isEmpty) {
//                             return 'Veuillez sélectionner une date et heure';
//                           }
//                           return null;
//                         },
//                       ),
//                       SizedBox(height: screenWidth < 360 ? 8 : 12),
//                       DropdownButtonFormField<String>(
//                         value: _assiduite,
//                         decoration: InputDecoration(
//                           labelText: 'Assiduité',
//                           labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: screenWidth < 360 ? 10 : 12),
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                         ),
//                         items: ['Présent', 'Absent']
//                             .map((value) => DropdownMenuItem(
//                                   value: value,
//                                   child: Text(
//                                     value,
//                                     style: GoogleFonts.poppins(
//                                       color: AppColors.textColor,
//                                       fontSize: screenWidth < 360 ? 10 : 12,
//                                     ),
//                                   ),
//                                 ))
//                             .toList(),
//                         onChanged: (value) {
//                           if (mounted) {
//                             setState(() {
//                               _assiduite = value!;
//                             });
//                           }
//                         },
//                         validator: (value) => value == null ? 'Veuillez sélectionner une assiduité' : null,
//                       ),
//                       SizedBox(height: screenWidth < 360 ? 8 : 12),
//                       DropdownButtonFormField<String>(
//                         value: _selectedPhase,
//                         decoration: InputDecoration(
//                           labelText: 'Phase',
//                           labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: screenWidth < 360 ? 10 : 12),
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                           hintText: widget.phases.isEmpty ? 'Aucune phase disponible' : null,
//                           errorText: widget.phases.isEmpty ? 'Aucune phase disponible. Ajoutez une phase via "Gérer les phases".' : null,
//                         ),
//                         items: widget.phases.isEmpty
//                             ? []
//                             : widget.phases
//                                 .map((phase) => DropdownMenuItem<String>(
//                                       value: phase['nom'] as String,
//                                       child: Text(
//                                         phase['nom'] as String,
//                                         style: GoogleFonts.poppins(
//                                           color: AppColors.textColor,
//                                           fontSize: screenWidth < 360 ? 10 : 12,
//                                         ),
//                                       ),
//                                     ))
//                                 .toList(),
//                         onChanged: widget.phases.isEmpty
//                             ? null
//                             : (value) {
//                                 if (value != null && mounted) {
//                                   _updateCompetences(value);
//                                 }
//                               },
//                         validator: (value) => value == null && !widget.phases.isEmpty ? 'Veuillez sélectionner une phase' : null,
//                       ),
//                       if (_assiduite == 'Présent' && competencesList.isNotEmpty) ...[
//                         SizedBox(height: screenWidth < 360 ? 12 : 16),
//                         Text(
//                           'Compétences',
//                           style: GoogleFonts.poppins(
//                             fontSize: screenWidth < 360 ? 14 : 16,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.textColor,
//                           ),
//                         ),
//                         ...competencesList.map((competence) {
//                           return Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               SizedBox(height: screenWidth < 360 ? 8 : 12),
//                               Text(
//                                 (competence.toString().replaceAll('_', ' ').capitalize()),
//                                 style: GoogleFonts.poppins(
//                                   fontSize: screenWidth < 360 ? 12 : 14,
//                                   fontWeight: FontWeight.w500,
//                                   color: AppColors.textColor,
//                                 ),
//                               ),
//                               Slider(
//                                 value: _competencesScores[competence] ?? 0.0,
//                                 min: 0.0,
//                                 max: _maxScore.toDouble(),
//                                 divisions: _maxScore,
//                                 label: _competencesScores[competence]?.toInt().toString(),
//                                 onChanged: (value) {
//                                   if (mounted) {
//                                     setState(() {
//                                       _competencesScores[competence] = value;
//                                     });
//                                   }
//                                 },
//                                 activeColor: AppColors.accentColor,
//                                 inactiveColor: AppColors.secondaryTextColor,
//                               ),
//                               Text(
//                                 '${_competencesScores[competence]?.toInt() ?? 0}/$_maxScore',
//                                 style: GoogleFonts.poppins(
//                                   fontSize: screenWidth < 360 ? 10 : 12,
//                                   fontWeight: FontWeight.bold,
//                                   color: AppColors.textColor,
//                                 ),
//                               ),
//                               SizedBox(height: screenWidth < 360 ? 6 : 8),
//                             ],
//                           );
//                         }).toList(),
//                       ],
//                       SizedBox(height: screenWidth < 360 ? 8 : 12),
//                       TextFormField(
//                         controller: _distanceController,
//                         decoration: InputDecoration(
//                           labelText: 'Distance Nagée (m)',
//                           labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: screenWidth < 360 ? 10 : 12),
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                         ),
//                         keyboardType: TextInputType.number,
//                         validator: (value) {
//                           if (_assiduite == 'Présent' && (value == null || value.isEmpty)) {
//                             return 'Veuillez entrer une distance';
//                           }
//                           if (value != null && value.isNotEmpty && int.tryParse(value) == null) {
//                             return 'Veuillez entrer un nombre valide';
//                           }
//                           return null;
//                         },
//                       ),
//                       SizedBox(height: screenWidth < 360 ? 8 : 12),
//                       TextFormField(
//                         controller: _observationController,
//                         decoration: InputDecoration(
//                           labelText: 'Observation',
//                           labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: screenWidth < 360 ? 10 : 12),
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                         ),
//                         maxLines: 3,
//                       ),
//                       SizedBox(height: screenWidth < 360 ? 8 : 12),
//                       TextFormField(
//                         controller: _coachController,
//                         decoration: InputDecoration(
//                           labelText: 'Coach',
//                           labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: screenWidth < 360 ? 10 : 12),
//                           border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
//                         ),
//                         validator: (value) {
//                           if (_assiduite == 'Présent' && (value == null || value.isEmpty)) {
//                             return 'Veuillez entrer le nom du coach';
//                           }
//                           return null;
//                         },
//                       ),
//                       SizedBox(height: screenWidth < 360 ? 12 : 16),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceEvenly,
//                         children: [
//                           ElevatedButton(
//                             onPressed: () => Navigator.pop(context),
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: const Color.fromARGB(255, 82, 42, 42),
//                               foregroundColor: AppColors.white,
//                               padding: EdgeInsets.symmetric(
//                                   vertical: screenWidth < 360 ? 6 : 8, horizontal: screenWidth < 360 ? 12 : 16),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                             ),
//                             child: Text(
//                               'Annuler',
//                               style: GoogleFonts.poppins(
//                                 fontSize: screenWidth < 360 ? 12 : 14,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                           ElevatedButton(
//                             onPressed: _saveSeance,
//                             style: ElevatedButton.styleFrom(
//                               backgroundColor: AppColors.accentColor,
//                               foregroundColor: AppColors.white,
//                               padding: EdgeInsets.symmetric(
//                                   vertical: screenWidth < 360 ? 6 : 8, horizontal: screenWidth < 360 ? 12 : 16),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(8),
//                               ),
//                             ),
//                             child: Text(
//                               widget.seance != null ? 'Mettre à jour' : 'Ajouter',
//                               style: GoogleFonts.poppins(
//                                 fontSize: screenWidth < 360 ? 12 : 14,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                  //   SizedBox(height: screenWidth < 360 ? 12 : 16),
                    
//                 ),
//               ),
//             ),
//     ));
//   }

//   @override
//   void dispose() {
//     _distanceController.dispose();
//     _observationController.dispose();
//     _coachController.dispose();
//     super.dispose();
//   }
// }




