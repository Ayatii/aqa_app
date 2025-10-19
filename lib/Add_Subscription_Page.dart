// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';

// class AddSubscriptionPage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AddSubscriptionPage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AddSubscriptionPageState createState() => _AddSubscriptionPageState();
// }

// class _AddSubscriptionPageState extends State<AddSubscriptionPage> {
//   final _formKey = GlobalKey<FormState>();
//   DateTime? _startDate;
//   DateTime? _endDate;
//   String? _subscriptionType;
//   String? _selectedGroupId;
//   List<Map<String, dynamic>> _groups = [];
//   bool _isLoading = true;

//   final List<String> _subscriptionTypes = [
//     'Starter 1 mois',
//     'Silver 3 mois',
//     'Gold 6 mois',
//     'Diamond 1 an',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _loadGroups();
//     _startDate = DateTime.now();
//     _endDate = _calculateEndDate(_startDate, _subscriptionTypes[0]); // Default to Starter 1 mois
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? [];
//       if (mounted) {
//         setState(() {
//           _groups = groups;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des groupes: $e', style: GoogleFonts.poppins(color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _selectDate(bool isStartDate) async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: _startDate ?? DateTime.now(),
//       firstDate: DateTime(2025),
//       lastDate: DateTime(2030),
//     );
//     if (picked != null && mounted) {
//       setState(() {
//         if (isStartDate) {
//           _startDate = picked;
//           _endDate = _calculateEndDate(picked, _subscriptionType) ?? _endDate;
//         } else {
//           _endDate = picked;
//         }
//       });
//     }
//   }

//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null) return _endDate;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 1 an': 12,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _saveSubscription() async {
//     if (!_formKey.currentState!.validate() || _startDate == null || _endDate == null || _subscriptionType == null || _selectedGroupId == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Veuillez remplir tous les champs correctement', style: GoogleFonts.poppins(color: AppColors.white)),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);
//     try {
//       await DbService().addSubscription(
//         adherentId: widget.adherentId,
//         startDate: _startDate!,
//         endDate: _endDate!,
//         subscriptionType: _subscriptionType!,
//         group: _selectedGroupId!,
//       );
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Abonnement ajouté avec succès', style: GoogleFonts.poppins(color: AppColors.white)),
//             backgroundColor: AppColors.accentColor,
//             duration: const Duration(seconds: 2),
//           ),
//         );
//         Navigator.pop(context, true);
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur: $e', style: GoogleFonts.poppins(color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Ajouter un Abonnement',
//           style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 20),
//         ),
//         backgroundColor: AppColors.primaryColor,
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.primaryColor))
//           : Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Form(
//                 key: _formKey,
//                 child: ListView(
//                   children: [
//                     Card(
//                       elevation: 4,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                       child: Padding(
//                         padding: const EdgeInsets.all(16.0),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Adhérent: ${widget.adherent['nom'] ?? 'Inconnu'} ${widget.adherent['prenom'] ?? 'Inconnu'}',
//                               style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textColor),
//                             ),
//                             const SizedBox(height: 16),
//                             TextFormField(
//                               readOnly: true,
//                               decoration: InputDecoration(
//                                 labelText: 'Date de début *',
//                                 suffixIcon: IconButton(
//                                   icon: Icon(Icons.calendar_today, color: AppColors.accentColor),
//                                   onPressed: () => _selectDate(true),
//                                 ),
//                                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                                 filled: true,
//                                 fillColor: Colors.grey[100],
//                               ),
//                               controller: TextEditingController(text: _startDate != null ? DateFormat('dd/MM/yyyy').format(_startDate!) : ''),
//                               validator: (value) => _startDate == null ? 'Sélectionnez une date de début' : null,
//                             ),
//                             const SizedBox(height: 16),
//                             TextFormField(
//                               readOnly: true,
//                               decoration: InputDecoration(
//                                 labelText: 'Date de fin *',
//                                 suffixIcon: IconButton(
//                                   icon: Icon(Icons.calendar_today, color: AppColors.accentColor),
//                                   onPressed: () => _selectDate(false),
//                                 ),
//                                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                                 filled: true,
//                                 fillColor: Colors.grey[100],
//                               ),
//                               controller: TextEditingController(text: _endDate != null ? DateFormat('dd/MM/yyyy').format(_endDate!) : ''),
//                               validator: (value) => _endDate == null ? 'Sélectionnez une date de fin' : null,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     Card(
//                       elevation: 4,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                       child: Padding(
//                         padding: const EdgeInsets.all(16.0),
//                         child: DropdownButtonFormField<String>(
//                           decoration: InputDecoration(
//                             labelText: 'Type d\'abonnement *',
//                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                             filled: true,
//                             fillColor: Colors.grey[100],
//                           ),
//                           value: _subscriptionType,
//                           items: _subscriptionTypes.map((type) {
//                             return DropdownMenuItem<String>(
//                               value: type,
//                               child: Text(type, style: GoogleFonts.poppins()),
//                             );
//                           }).toList(),
//                           onChanged: (value) {
//                             setState(() {
//                               _subscriptionType = value;
//                               if (_startDate != null) {
//                                 _endDate = _calculateEndDate(_startDate, value);
//                               }
//                             });
//                           },
//                           validator: (value) => value == null ? 'Choisissez un type d\'abonnement' : null,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     Card(
//                       elevation: 4,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                       child: Padding(
//                         padding: const EdgeInsets.all(16.0),
//                         child: DropdownButtonFormField<String>(
//                           decoration: InputDecoration(
//                             labelText: 'Groupe *',
//                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                             filled: true,
//                             fillColor: Colors.grey[100],
//                           ),
//                           value: _selectedGroupId,
//                           items: _groups.map((group) {
//                             return DropdownMenuItem<String>(
//                               value: group['id'],
//                               child: Text(group['nom'] ?? 'Groupe sans nom', style: GoogleFonts.poppins()),
//                             );
//                           }).toList(),
//                           onChanged: (value) => setState(() => _selectedGroupId = value),
//                           validator: (value) => value == null ? 'Choisissez un groupe' : null,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     ElevatedButton(
//                       onPressed: _isLoading ? null : _saveSubscription,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.accentColor,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                         elevation: 4,
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.save, color: AppColors.white, size: 18),
//                           const SizedBox(width: 8),
//                           Text(
//                             'Enregistrer',
//                             style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 16),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }





// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:intl/date_symbol_data_local.dart';

// class AddSubscriptionPage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AddSubscriptionPage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AddSubscriptionPageState createState() => _AddSubscriptionPageState();
// }

// class _AddSubscriptionPageState extends State<AddSubscriptionPage> {
//   final _formKey = GlobalKey<FormState>();
//   DateTime? _startDate;
//   DateTime? _endDate;
//   String? _subscriptionType;
//   String? _selectedGroupId;
//   List<Map<String, dynamic>> _groups = [];
//   bool _isLoading = true;

//   final List<String> _subscriptionTypes = [
//     'Starter 1 mois',
//     'Silver 3 mois',
//     'Gold 6 mois',
//     'Diamond 1 an',
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _initializeDateFormatting();
//     _loadGroups();
//     _startDate = DateTime.now();
//     _endDate = _calculateEndDate(_startDate, _subscriptionTypes[0]); // Default to Starter 1 mois
//   }

//   Future<void> _initializeDateFormatting() async {
//     try {
//       await initializeDateFormatting('fr_FR', null);
//       if (mounted) {
//         setState(() {}); // Rafraîchir si nécessaire
//       }
//     } catch (e) {
//       print('Erreur lors de l\'initialisation de la localisation des dates: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur d\'initialisation des dates: $e', style: GoogleFonts.poppins(color: AppColors.white)),
//             backgroundColor: Colors.red,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? [];
//       if (mounted) {
//         setState(() {
//           _groups = groups;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des groupes: $e', style: GoogleFonts.poppins(color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _selectDate(bool isStartDate) async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: _startDate ?? DateTime.now(),
//       firstDate: DateTime(2025),
//       lastDate: DateTime(2030),
//     );
//     if (picked != null && mounted) {
//       setState(() {
//         if (isStartDate) {
//           _startDate = picked;
//           _endDate = _calculateEndDate(picked, _subscriptionType) ?? _endDate;
//         } else {
//           _endDate = picked;
//         }
//       });
//     }
//   }

//   DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
//     if (startDate == null || subscriptionType == null) return _endDate;
//     final monthsToAdd = {
//       'Starter 1 mois': 1,
//       'Silver 3 mois': 3,
//       'Gold 6 mois': 6,
//       'Diamond 1 an': 12,
//     }[subscriptionType] ?? 1;
//     return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
//   }

//   Future<void> _saveSubscription() async {
//     if (!_formKey.currentState!.validate() || _startDate == null || _endDate == null || _subscriptionType == null || _selectedGroupId == null) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Veuillez remplir tous les champs correctement', style: GoogleFonts.poppins(color: AppColors.white)),
//           backgroundColor: Colors.red,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);
//     try {
//       await DbService().addSubscription(
//         adherentId: widget.adherentId,
//         startDate: _startDate!,
//         endDate: _endDate!,
//         subscriptionType: _subscriptionType!,
//         group: _selectedGroupId!,
//       );
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Subscription ajoutée avec succès', style: GoogleFonts.poppins(color: AppColors.white)),
//             backgroundColor: AppColors.accentColor,
//             duration: const Duration(seconds: 2),
//           ),
//         );
//         Navigator.pop(context, true);
//       }
//     } catch (e) {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur: $e', style: GoogleFonts.poppins(color: AppColors.white)),
//             backgroundColor: Colors.red,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Ajouter un Abonnement',
//           style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 20),
//         ),
//         backgroundColor: AppColors.primaryColor,
//         elevation: 0,
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: AppColors.primaryColor))
//           : Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Form(
//                 key: _formKey,
//                 child: ListView(
//                   children: [
//                     Card(
//                       elevation: 4,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                       child: Padding(
//                         padding: const EdgeInsets.all(16.0),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.start,
//                           children: [
//                             Text(
//                               'Adhérent: ${widget.adherent['nom']} ${widget.adherent['prenom']}',
//                               style: GoogleFonts.poppins(fontSize: 18, fontWeight: FontWeight.w600, color: AppColors.textColor),
//                             ),
//                             const SizedBox(height: 16),
//                             TextFormField(
//                               readOnly: true,
//                               decoration: InputDecoration(
//                                 labelText: 'Date de début *',
//                                 suffixIcon: IconButton(
//                                   icon: Icon(Icons.calendar_today, color: AppColors.accentColor),
//                                   onPressed: () => _selectDate(true),
//                                 ),
//                                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                                 filled: true,
//                                 fillColor: Colors.grey[100],
//                               ),
//                               controller: TextEditingController(text: _startDate != null ? DateFormat('dd/MM/yyyy').format(_startDate!) : ''),
//                               validator: (value) => _startDate == null ? 'Sélectionnez une date de début' : null,
//                             ),
//                             const SizedBox(height: 16),
//                             TextFormField(
//                               readOnly: true,
//                               decoration: InputDecoration(
//                                 labelText: 'Date de fin *',
//                                 suffixIcon: IconButton(
//                                   icon: Icon(Icons.calendar_today, color: AppColors.accentColor),
//                                   onPressed: () => _selectDate(false),
//                                 ),
//                                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                                 filled: true,
//                                 fillColor: Colors.grey[100],
//                               ),
//                               controller: TextEditingController(text: _endDate != null ? DateFormat('dd/MM/yyyy').format(_endDate!) : ''),
//                               validator: (value) => _endDate == null ? 'Sélectionnez une date de fin' : null,
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     Card(
//                       elevation: 4,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                       child: Padding(
//                         padding: const EdgeInsets.all(16.0),
//                         child: DropdownButtonFormField<String>(
//                           decoration: InputDecoration(
//                             labelText: 'Type d\'abonnement *',
//                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                             filled: true,
//                             fillColor: Colors.grey[100],
//                           ),
//                           value: _subscriptionType,
//                           items: _subscriptionTypes.map((type) {
//                             return DropdownMenuItem<String>(
//                               value: type,
//                               child: Text(type, style: GoogleFonts.poppins()),
//                             );
//                           }).toList(),
//                           onChanged: (value) {
//                             setState(() {
//                               _subscriptionType = value;
//                               if (_startDate != null) {
//                                 _endDate = _calculateEndDate(_startDate, value);
//                               }
//                             });
//                           },
//                           validator: (value) => value == null ? 'Choisissez un type d\'abonnement' : null,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 20),
//                     Card(
//                       elevation: 4,
//                       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                       child: Padding(
//                         padding: const EdgeInsets.all(16.0),
//                         child: DropdownButtonFormField<String>(
//                           decoration: InputDecoration(
//                             labelText: 'Groupe *',
//                             border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                             filled: true,
//                             fillColor: Colors.grey[100],
//                           ),
//                           value: _selectedGroupId,
//                           items: _groups.map((group) {
//                             return DropdownMenuItem<String>(
//                               value: group['id'],
//                               child: Text(group['nom'] ?? 'Groupe sans nom', style: GoogleFonts.poppins()),
//                             );
//                           }).toList(),
//                           onChanged: (value) => setState(() => _selectedGroupId = value),
//                           validator: (value) => value == null ? 'Choisissez un groupe' : null,
//                         ),
//                       ),
//                     ),
//                     const SizedBox(height: 24),
//                     ElevatedButton(
//                       onPressed: _isLoading ? null : _saveSubscription,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.accentColor,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                         elevation: 4,
//                       ),
//                       child: Row(
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Icon(Icons.save, color: AppColors.white, size: 18),
//                           const SizedBox(width: 8),
//                           Text(
//                             'Enregistrer',
//                             style: GoogleFonts.poppins(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 16),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//     );
//   }
// }





// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:intl/date_symbol_data_local.dart';

// class AddSubscriptionPage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AddSubscriptionPage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AddSubscriptionPageState createState() => _AddSubscriptionPageState();
// }

// class _AddSubscriptionPageState extends State<AddSubscriptionPage> with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   DateTime? _startDate;
//   DateTime? _endDate;
//   String? _subscriptionType;
//   String? _selectedGroupId;
//   List<Map<String, dynamic>> _groups = [];
//   bool _isLoading = true;

//   final List<String> _subscriptionTypes = [
//     'Starter 1 mois',
//     'Silver 3 mois',
//     'Gold 6 mois',
//     'Diamond 1 an',
//   ];

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 300),
//     );
//     _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
//     _animationController.forward();
//     _initializeDateFormatting();
//     _loadGroups();
//     _startDate = DateTime.now();
//     _endDate = _calculateEndDate(_startDate, _subscriptionTypes[0]);
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _initializeDateFormatting() async {
//     try {
//       await initializeDateFormatting('fr_FR', null);
//       if (mounted) setState(() {});
//     } catch (e) {
//       print('Erreur lors de l\'initialisation des dates: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur d\'initialisation des dates: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? [];
//       if (mounted) {
//         setState(() {
//           _groups = groups;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur lors du chargement des groupes: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des groupes: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _selectDate(bool isStartDate) async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: _startDate ?? DateTime.now(),
//       firstDate: DateTime(2025),
//       lastDate: DateTime(2030),
//     );
//     if (picked != null && mounted) {
//       setState(() {
//         if (isStartDate) {
//           _startDate = picked;
//           _endDate = _calculateEndDate(picked, _subscriptionType);
//         } else {
//           _endDate = picked;
//         }
//       });
//     }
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

//   Future<void> _saveSubscription() async {
//     print('Début de _saveSubscription');
//     if (_formKey.currentState == null || !_formKey.currentState!.validate() || _startDate == null || _endDate == null || _subscriptionType == null || _selectedGroupId == null) {
//       print('Validation échouée - _startDate: $_startDate, _endDate: $_endDate, _subscriptionType: $_subscriptionType, _selectedGroupId: $_selectedGroupId');
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Veuillez remplir tous les champs correctement', style: TextStyle(color: Colors.white, fontSize: 12)),
//           backgroundColor: Colors.red,
//           duration: Duration(seconds: 3),
//         ),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);
//     print('Enregistrement en cours...');
//     try {
//       print('Appel à DbService avec: adherentId=${widget.adherentId}, startDate=$_startDate, endDate=$_endDate, subscriptionType=$_subscriptionType, group=$_selectedGroupId');
//       await DbService().addSubscription(
//         adherentId: widget.adherentId,
//         startDate: _startDate!,
//         endDate: _endDate!,
//         subscriptionType: _subscriptionType!,
//         group: _selectedGroupId!,
//       );
//       print('Enregistrement réussi');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Abonnement ajouté avec succès', style: TextStyle(color: Colors.white, fontSize: 12)),
//             backgroundColor: Colors.green,
//             duration: Duration(seconds: 2),
//           ),
//         );
//         Navigator.pop(context, true);
//       }
//     } catch (e) {
//       print('Erreur lors de l\'enregistrement: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//       print('Chargement désactivé');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 600;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Ajouter un Abonnement',
//           style: GoogleFonts.poppins(
//             color: AppColors.white,
//             fontSize: isMobile ? 18 : 22,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         flexibleSpace: Container(decoration: BoxDecoration(gradient: AppColors.primaryGradient)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         elevation: 0,
//         backgroundColor: Colors.transparent,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: Colors.blue))
//           : RawKeyboardListener(
//               focusNode: FocusNode(),
//               autofocus: true,
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 300),
//                 decoration: BoxDecoration(gradient: AppColors.accentGradient),
//                 child: SingleChildScrollView(
//                   child: Padding(
//                     padding: EdgeInsets.all(isMobile ? 12.0 : 24.0),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.stretch,
//                         children: [
//                           FadeTransition(
//                             opacity: _fadeAnimation,
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 300),
//                               curve: Curves.easeInOut,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(16),
//                                 color: AppColors.lightBackgroundColor.withOpacity(0.9),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: AppColors.shadowColor.withOpacity(0.2),
//                                     blurRadius: 10,
//                                     offset: const Offset(0, 4),
//                                   ),
//                                 ],
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'Adhérent: ${widget.adherent['nom']} ${widget.adherent['prenom']}',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: isMobile ? 14 : 16,
//                                         fontWeight: FontWeight.w500,
//                                         color: AppColors.textColor,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 12),
//                                     TextFormField(
//                                       readOnly: true,
//                                       decoration: InputDecoration(
//                                         labelText: 'Date de début *',
//                                         labelStyle: TextStyle(color: AppColors.secondaryTextColor, fontSize: isMobile ? 12 : 14),
//                                         suffixIcon: IconButton(
//                                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: isMobile ? 18 : 20),
//                                           onPressed: () => _selectDate(true),
//                                         ),
//                                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                                         focusedBorder: OutlineInputBorder(
//                                           borderSide: BorderSide(color: AppColors.accentColor),
//                                           borderRadius: BorderRadius.circular(12),
//                                         ),
//                                         filled: true,
//                                         fillColor: AppColors.backgroundStart,
//                                       ),
//                                       controller: TextEditingController(text: _startDate != null ? DateFormat('dd/MM/yyyy').format(_startDate!) : ''),
//                                       validator: (value) => _startDate == null ? 'Sélectionnez une date' : null,
//                                       style: GoogleFonts.poppins(fontSize: isMobile ? 12 : 14),
//                                     ),
//                                     const SizedBox(height: 12),
//                                     TextFormField(
//                                       readOnly: true,
//                                       decoration: InputDecoration(
//                                         labelText: 'Date de fin *',
//                                         labelStyle: TextStyle(color: AppColors.secondaryTextColor, fontSize: isMobile ? 12 : 14),
//                                         suffixIcon: IconButton(
//                                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: isMobile ? 18 : 20),
//                                           onPressed: () => _selectDate(false),
//                                         ),
//                                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                                         focusedBorder: OutlineInputBorder(
//                                           borderSide: BorderSide(color: AppColors.accentColor),
//                                           borderRadius: BorderRadius.circular(12),
//                                         ),
//                                         filled: true,
//                                         fillColor: AppColors.backgroundStart,
//                                       ),
//                                       controller: TextEditingController(text: _endDate != null ? DateFormat('dd/MM/yyyy').format(_endDate!) : ''),
//                                       validator: (value) => _endDate == null ? 'Sélectionnez une date' : null,
//                                       style: GoogleFonts.poppins(fontSize: isMobile ? 12 : 14),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           FadeTransition(
//                             opacity: _fadeAnimation,
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 300),
//                               curve: Curves.easeInOut,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(16),
//                                 color: AppColors.lightBackgroundColor.withOpacity(0.9),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: AppColors.shadowColor.withOpacity(0.2),
//                                     blurRadius: 10,
//                                     offset: const Offset(0, 4),
//                                   ),
//                                 ],
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: DropdownButtonFormField<String>(
//                                   value: _subscriptionType,
//                                   items: _subscriptionTypes.map((type) {
//                                     return DropdownMenuItem<String>(
//                                       value: type,
//                                       child: Text(type, style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: isMobile ? 12 : 14)),
//                                     );
//                                   }).toList(),
//                                   onChanged: _isLoading
//                                       ? null
//                                       : (value) {
//                                           setState(() {
//                                             _subscriptionType = value;
//                                             if (_startDate != null) {
//                                               _endDate = _calculateEndDate(_startDate, value);
//                                             }
//                                             _animationController.forward(from: 0);
//                                           });
//                                         },
//                                   decoration: InputDecoration(
//                                     labelText: 'Type d\'abonnement *',
//                                     labelStyle: TextStyle(color: AppColors.secondaryTextColor, fontSize: isMobile ? 12 : 14),
//                                     prefixIcon: Icon(Icons.event, color: AppColors.accentColor, size: isMobile ? 18 : 20),
//                                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                                     focusedBorder: OutlineInputBorder(
//                                       borderSide: BorderSide(color: AppColors.accentColor),
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     filled: true,
//                                     fillColor: AppColors.backgroundStart,
//                                   ),
//                                   validator: (value) => value == null ? 'Choisissez un type' : null,
//                                   style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: isMobile ? 12 : 14),
//                                   dropdownColor: AppColors.lightBackgroundColor,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           FadeTransition(
//                             opacity: _fadeAnimation,
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 300),
//                               curve: Curves.easeInOut,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(16),
//                                 color: AppColors.lightBackgroundColor.withOpacity(0.9),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: AppColors.shadowColor.withOpacity(0.2),
//                                     blurRadius: 10,
//                                     offset: const Offset(0, 4),
//                                   ),
//                                 ],
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: DropdownButtonFormField<String>(
//                                   value: _selectedGroupId,
//                                   hint: Text('Sélectionnez un groupe', style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: isMobile ? 12 : 14)),
//                                   items: _groups.map((group) {
//                                     return DropdownMenuItem<String>(
//                                       value: group['id'],
//                                       child: Text(group['nom'] ?? 'Groupe sans nom', style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: isMobile ? 12 : 14)),
//                                     );
//                                   }).toList(),
//                                   onChanged: _isLoading
//                                       ? null
//                                       : (value) {
//                                           setState(() {
//                                             _selectedGroupId = value;
//                                             _animationController.forward(from: 0);
//                                           });
//                                         },
//                                   decoration: InputDecoration(
//                                     labelText: 'Groupe *',
//                                     labelStyle: TextStyle(color: AppColors.secondaryTextColor, fontSize: isMobile ? 12 : 14),
//                                     prefixIcon: Icon(Icons.group, color: AppColors.accentColor, size: isMobile ? 18 : 20),
//                                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                                     focusedBorder: OutlineInputBorder(
//                                       borderSide: BorderSide(color: AppColors.accentColor),
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     filled: true,
//                                     fillColor: AppColors.backgroundStart,
//                                   ),
//                                   validator: (value) => value == null ? 'Choisissez un groupe' : null,
//                                   style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: isMobile ? 12 : 14),
//                                   dropdownColor: AppColors.lightBackgroundColor,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           AnimatedContainer(
//                             duration: const Duration(milliseconds: 200),
//                             curve: Curves.easeInOut,
//                             decoration: BoxDecoration(
//                               color: AppColors.accentColor,
//                               borderRadius: BorderRadius.circular(12),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: AppColors.accentColor.withOpacity(_isLoading ? 0.3 : 0.6),
//                                   blurRadius: 12,
//                                   offset: const Offset(0, 4),
//                                 ),
//                               ],
//                             ),
//                             child: Material(
//                               color: Colors.transparent,
//                               child: InkWell(
//                                 borderRadius: BorderRadius.circular(12),
//                                 onTap: _isLoading ? null : _saveSubscription,
//                                 splashColor: AppColors.white.withOpacity(0.3),
//                                 highlightColor: AppColors.white.withOpacity(0.1),
//                                 child: Padding(
//                                   padding: const EdgeInsets.symmetric(vertical: 12),
//                                   child: Center(
//                                     child: _isLoading
//                                         ? const SizedBox(
//                                             width: 20,
//                                             height: 20,
//                                             child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
//                                           )
//                                         : Text(
//                                             'Enregistrer',
//                                             style: GoogleFonts.poppins(
//                                               fontSize: isMobile ? 12 : 14,
//                                               color: AppColors.white,
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                           ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }
// }


/////////////avec multipe choix
///
///

// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:intl/date_symbol_data_local.dart';

// class AddSubscriptionPage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AddSubscriptionPage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AddSubscriptionPageState createState() => _AddSubscriptionPageState();
// }

// class _AddSubscriptionPageState extends State<AddSubscriptionPage> with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   DateTime? _startDate;
//   DateTime? _endDate;
//   String? _subscriptionType;
//   List<String> _selectedGroupIds = []; // Liste pour stocker plusieurs IDs de groupes
//   List<Map<String, dynamic>> _groups = [];
//   bool _isLoading = true;

//   final List<String> _subscriptionTypes = [
//     'Starter 1 mois',
//     'Silver 3 mois',
//     'Gold 6 mois',
//     'Diamond 1 an',
//   ];

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 300),
//     );
//     _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
//     _animationController.forward();
//     _initializeDateFormatting();
//     _loadGroups();
//     _startDate = DateTime.now();
//     _endDate = _calculateEndDate(_startDate, _subscriptionTypes[0]);
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _initializeDateFormatting() async {
//     try {
//       await initializeDateFormatting('fr_FR', null);
//       if (mounted) setState(() {});
//     } catch (e) {
//       print('Erreur lors de l\'initialisation des dates: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur d\'initialisation des dates: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? [];
//       if (mounted) {
//         setState(() {
//           _groups = groups;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur lors du chargement des groupes: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des groupes: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _selectDate(bool isStartDate) async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: _startDate ?? DateTime.now(),
//       firstDate: DateTime(2025),
//       lastDate: DateTime(2030),
//     );
//     if (picked != null && mounted) {
//       setState(() {
//         if (isStartDate) {
//           _startDate = picked;
//           _endDate = _calculateEndDate(picked, _subscriptionType);
//         } else {
//           _endDate = picked;
//         }
//       });
//     }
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

//   Future<void> _selectMultipleGroups(bool isMobile) async {
//     final List<String> selectedIds = List.from(_selectedGroupIds);
//     await showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           title: Text('Sélectionner les groupes', style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: isMobile ? 16 : 18)),
//           content: SingleChildScrollView(
//             child: ListBody(
//               children: _groups.map((group) {
//                 return CheckboxListTile(
//                   title: Text(group['nom'] ?? 'Groupe sans nom', style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: isMobile ? 12 : 14)),
//                   value: selectedIds.contains(group['id']),
//                   onChanged: _isLoading
//                       ? null
//                       : (bool? value) {
//                           if (value == true) {
//                             if (!selectedIds.contains(group['id'])) {
//                               selectedIds.add(group['id']);
//                             }
//                           } else {
//                             selectedIds.remove(group['id']);
//                           }
//                         },
//                   controlAffinity: ListTileControlAffinity.leading,
//                   activeColor: AppColors.accentColor,
//                 );
//               }).toList(),
//             ),
//           ),
//           actions: [
//             TextButton(
//               child: Text('Annuler', style: GoogleFonts.poppins(color: AppColors.accentColor, fontSize: isMobile ? 12 : 14)),
//               onPressed: () => Navigator.pop(context),
//             ),
//             TextButton(
//               child: Text('Valider', style: GoogleFonts.poppins(color: AppColors.accentColor, fontSize: isMobile ? 12 : 14)),
//               onPressed: () {
//                 setState(() {
//                   _selectedGroupIds = selectedIds;
//                   _animationController.forward(from: 0);
//                 });
//                 Navigator.pop(context);
//               },
//             ),
//           ],
//         );
//       },
//     );
//   }

//   Future<void> _saveSubscription() async {
//     print('Début de _saveSubscription');
//     if (_formKey.currentState == null || !_formKey.currentState!.validate() || _startDate == null || _endDate == null || _subscriptionType == null || _selectedGroupIds.isEmpty) {
//       print('Validation échouée - _startDate: $_startDate, _endDate: $_endDate, _subscriptionType: $_subscriptionType, _selectedGroupIds: $_selectedGroupIds');
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(
//           content: Text('Veuillez remplir tous les champs correctement', style: TextStyle(color: Colors.white, fontSize: 12)),
//           backgroundColor: Colors.red,
//           duration: Duration(seconds: 3),
//         ),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);
//     print('Enregistrement en cours...');
//     try {
//       print('Appel à DbService avec: adherentId=${widget.adherentId}, startDate=$_startDate, endDate=$_endDate, subscriptionType=$_subscriptionType, groupIds=$_selectedGroupIds');
//       await DbService().addSubscription(
//         adherentId: widget.adherentId,
//         startDate: _startDate!,
//         endDate: _endDate!,
//         subscriptionType: _subscriptionType!,
//         groupIds: _selectedGroupIds,
//       );
//       print('Enregistrement réussi');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(
//             content: Text('Abonnement ajouté avec succès', style: TextStyle(color: Colors.white, fontSize: 12)),
//             backgroundColor: Colors.green,
//             duration: Duration(seconds: 2),
//           ),
//         );
//         Navigator.pop(context, true);
//       }
//     } catch (e) {
//       print('Erreur lors de l\'enregistrement: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//       print('Chargement désactivé');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 600; // Définition de isMobile ici

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Ajouter un Abonnement',
//           style: GoogleFonts.poppins(
//             color: AppColors.white,
//             fontSize: isMobile ? 18 : 22,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         flexibleSpace: Container(decoration: BoxDecoration(gradient: AppColors.primaryGradient)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: Colors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         elevation: 0,
//         backgroundColor: Colors.transparent,
//       ),
//       body: _isLoading
//           ? const Center(child: CircularProgressIndicator(color: Colors.blue))
//           : RawKeyboardListener(
//               focusNode: FocusNode(),
//               autofocus: true,
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 300),
//                 decoration: BoxDecoration(gradient: AppColors.accentGradient),
//                 child: SingleChildScrollView(
//                   child: Padding(
//                     padding: EdgeInsets.all(isMobile ? 12.0 : 24.0),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.stretch,
//                         children: [
//                           FadeTransition(
//                             opacity: _fadeAnimation,
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 300),
//                               curve: Curves.easeInOut,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(16),
//                                 color: AppColors.lightBackgroundColor.withOpacity(0.9),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: AppColors.shadowColor.withOpacity(0.2),
//                                     blurRadius: 10,
//                                     offset: const Offset(0, 4),
//                                   ),
//                                 ],
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'Adhérent: ${widget.adherent['nom']} ${widget.adherent['prenom']}',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: isMobile ? 14 : 16,
//                                         fontWeight: FontWeight.w500,
//                                         color: AppColors.textColor,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 12),
//                                     TextFormField(
//                                       readOnly: true,
//                                       decoration: InputDecoration(
//                                         labelText: 'Date de début *',
//                                         labelStyle: TextStyle(color: AppColors.secondaryTextColor, fontSize: isMobile ? 12 : 14),
//                                         suffixIcon: IconButton(
//                                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: isMobile ? 18 : 20),
//                                           onPressed: () => _selectDate(true),
//                                         ),
//                                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                                         focusedBorder: OutlineInputBorder(
//                                           borderSide: BorderSide(color: AppColors.accentColor),
//                                           borderRadius: BorderRadius.circular(12),
//                                         ),
//                                         filled: true,
//                                         fillColor: AppColors.backgroundStart,
//                                       ),
//                                       controller: TextEditingController(text: _startDate != null ? DateFormat('dd/MM/yyyy').format(_startDate!) : ''),
//                                       validator: (value) => _startDate == null ? 'Sélectionnez une date' : null,
//                                       style: GoogleFonts.poppins(fontSize: isMobile ? 12 : 14),
//                                     ),
//                                     const SizedBox(height: 12),
//                                     TextFormField(
//                                       readOnly: true,
//                                       decoration: InputDecoration(
//                                         labelText: 'Date de fin *',
//                                         labelStyle: TextStyle(color: AppColors.secondaryTextColor, fontSize: isMobile ? 12 : 14),
//                                         suffixIcon: IconButton(
//                                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: isMobile ? 18 : 20),
//                                           onPressed: () => _selectDate(false),
//                                         ),
//                                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                                         focusedBorder: OutlineInputBorder(
//                                           borderSide: BorderSide(color: AppColors.accentColor),
//                                           borderRadius: BorderRadius.circular(12),
//                                         ),
//                                         filled: true,
//                                         fillColor: AppColors.backgroundStart,
//                                       ),
//                                       controller: TextEditingController(text: _endDate != null ? DateFormat('dd/MM/yyyy').format(_endDate!) : ''),
//                                       validator: (value) => _endDate == null ? 'Sélectionnez une date' : null,
//                                       style: GoogleFonts.poppins(fontSize: isMobile ? 12 : 14),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           FadeTransition(
//                             opacity: _fadeAnimation,
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 300),
//                               curve: Curves.easeInOut,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(16),
//                                 color: AppColors.lightBackgroundColor.withOpacity(0.9),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: AppColors.shadowColor.withOpacity(0.2),
//                                     blurRadius: 10,
//                                     offset: const Offset(0, 4),
//                                   ),
//                                 ],
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: DropdownButtonFormField<String>(
//                                   value: _subscriptionType,
//                                   items: _subscriptionTypes.map((type) {
//                                     return DropdownMenuItem<String>(
//                                       value: type,
//                                       child: Text(type, style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: isMobile ? 12 : 14)),
//                                     );
//                                   }).toList(),
//                                   onChanged: _isLoading
//                                       ? null
//                                       : (value) {
//                                           setState(() {
//                                             _subscriptionType = value;
//                                             if (_startDate != null) {
//                                               _endDate = _calculateEndDate(_startDate, value);
//                                             }
//                                             _animationController.forward(from: 0);
//                                           });
//                                         },
//                                   decoration: InputDecoration(
//                                     labelText: 'Type d\'abonnement *',
//                                     labelStyle: TextStyle(color: AppColors.secondaryTextColor, fontSize: isMobile ? 12 : 14),
//                                     prefixIcon: Icon(Icons.event, color: AppColors.accentColor, size: isMobile ? 18 : 20),
//                                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                                     focusedBorder: OutlineInputBorder(
//                                       borderSide: BorderSide(color: AppColors.accentColor),
//                                       borderRadius: BorderRadius.circular(12),
//                                     ),
//                                     filled: true,
//                                     fillColor: AppColors.backgroundStart,
//                                   ),
//                                   validator: (value) => value == null ? 'Choisissez un type' : null,
//                                   style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: isMobile ? 12 : 14),
//                                   dropdownColor: AppColors.lightBackgroundColor,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           FadeTransition(
//                             opacity: _fadeAnimation,
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 300),
//                               curve: Curves.easeInOut,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(16),
//                                 color: AppColors.lightBackgroundColor.withOpacity(0.9),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: AppColors.shadowColor.withOpacity(0.2),
//                                     blurRadius: 10,
//                                     offset: const Offset(0, 4),
//                                   ),
//                                 ],
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: InkWell(
//                                   onTap: _isLoading ? null : () => _selectMultipleGroups(isMobile),
//                                   child: InputDecorator(
//                                     decoration: InputDecoration(
//                                       labelText: 'Groupes *',
//                                       labelStyle: TextStyle(color: AppColors.secondaryTextColor, fontSize: isMobile ? 12 : 14),
//                                       prefixIcon: Icon(Icons.group, color: AppColors.accentColor, size: isMobile ? 18 : 20),
//                                       border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                                       focusedBorder: OutlineInputBorder(
//                                         borderSide: BorderSide(color: AppColors.accentColor),
//                                         borderRadius: BorderRadius.circular(12),
//                                       ),
//                                       filled: true,
//                                       fillColor: AppColors.backgroundStart,
//                                     ),
//                                     child: Text(
//                                       _selectedGroupIds.isEmpty
//                                           ? 'Sélectionnez un ou plusieurs groupes'
//                                           : _groups
//                                               .where((group) => _selectedGroupIds.contains(group['id']))
//                                               .map((group) => group['nom'] ?? 'Groupe sans nom')
//                                               .join(', '),
//                                       style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: isMobile ? 12 : 14),
//                                     ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           AnimatedContainer(
//                             duration: const Duration(milliseconds: 200),
//                             curve: Curves.easeInOut,
//                             decoration: BoxDecoration(
//                               color: AppColors.accentColor,
//                               borderRadius: BorderRadius.circular(12),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: AppColors.accentColor.withOpacity(_isLoading ? 0.3 : 0.6),
//                                   blurRadius: 12,
//                                   offset: const Offset(0, 4),
//                                 ),
//                               ],
//                             ),
//                             child: Material(
//                               color: Colors.transparent,
//                               child: InkWell(
//                                 borderRadius: BorderRadius.circular(12),
//                                 onTap: _isLoading ? null : _saveSubscription,
//                                 splashColor: AppColors.white.withOpacity(0.3),
//                                 highlightColor: AppColors.white.withOpacity(0.1),
//                                 child: Padding(
//                                   padding: const EdgeInsets.symmetric(vertical: 12),
//                                   child: Center(
//                                     child: _isLoading
//                                         ? const SizedBox(
//                                             width: 20,
//                                             height: 20,
//                                             child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
//                                           )
//                                         : Text(
//                                             'Enregistrer',
//                                             style: GoogleFonts.poppins(
//                                               fontSize: isMobile ? 12 : 14,
//                                               color: AppColors.white,
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                           ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }
// }
















// import 'package:aqa_app/Database_Service.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:intl/intl.dart';
// import 'package:intl/date_symbol_data_local.dart';
// import 'package:multi_select_flutter/multi_select_flutter.dart';

// class AddSubscriptionPage extends StatefulWidget {
//   final String adherentId;
//   final Map<String, dynamic> adherent;

//   const AddSubscriptionPage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

//   @override
//   _AddSubscriptionPageState createState() => _AddSubscriptionPageState();
// }

// class _AddSubscriptionPageState extends State<AddSubscriptionPage> with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   DateTime? _startDate;
//   DateTime? _endDate;
//   String? _subscriptionType;
//   Set<String> _selectedGroupIds = {};
//   List<Map<String, dynamic>> _groups = [
//     {'id': 'couche', 'nom': 'Couché'},
//     {'id': 'decouche', 'nom': 'Découché'},
//   ];
//   bool _isLoading = true;

//   final List<String> _subscriptionTypes = [
//     'Starter 1 mois',
//     'Silver 3 mois',
//     'Gold 6 mois',
//     'Diamond 9 mois',
//   ];

//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 300),
//     );
//     _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
//     _animationController.forward();
//     _initializeDateFormatting();
//     _loadGroups();
//     _startDate = DateTime.now();
//     _endDate = _calculateEndDate(_startDate, _subscriptionTypes[0]);
//     _subscriptionType = _subscriptionTypes[0];
//   }

//   @override
//   void dispose() {
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _initializeDateFormatting() async {
//     try {
//       await initializeDateFormatting('fr_FR', null);
//       if (mounted) setState(() {});
//     } catch (e) {
//       print('Erreur lors de l\'initialisation des dates: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur d\'initialisation des dates: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _loadGroups() async {
//     try {
//       final groups = await DbService().getAllGroupes() ?? _groups;
//       if (mounted) {
//         setState(() {
//           _groups = groups.isNotEmpty ? groups : _groups;
//           _isLoading = false;
//         });
//       }
//     } catch (e) {
//       print('Erreur lors du chargement des groupes: $e');
//       if (mounted) {
//         setState(() => _isLoading = false);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des groupes: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _selectDate(bool isStartDate) async {
//     final picked = await showDatePicker(
//       context: context,
//       initialDate: _startDate ?? DateTime.now(),
//       firstDate: DateTime(2025),
//       lastDate: DateTime(2030),
//       builder: (context, child) {
//         return Theme(
//           data: ThemeData.light().copyWith(
//             colorScheme: ColorScheme.light(
//               primary: AppColors.accentColor,
//               onPrimary: AppColors.white,
//               surface: AppColors.lightBackgroundColor,
//             ),
//             dialogBackgroundColor: AppColors.lightBackgroundColor,
//           ),
//           child: child!,
//         );
//       },
//     );
//     if (picked != null && mounted) {
//       setState(() {
//         if (isStartDate) {
//           _startDate = picked;
//           _endDate = _calculateEndDate(picked, _subscriptionType);
//         } else {
//           _endDate = picked;
//         }
//         _animationController.forward(from: 0);
//       });
//     }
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

//   Future<void> _saveSubscription() async {
//     print('Début de _saveSubscription');
//     if (_formKey.currentState == null || !_formKey.currentState!.validate() || _startDate == null || _endDate == null || _subscriptionType == null || _selectedGroupIds.isEmpty) {
//       print('Validation échouée - _startDate: $_startDate, _endDate: $_endDate, _subscriptionType: $_subscriptionType, _selectedGroupIds: $_selectedGroupIds');
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Veuillez remplir tous les champs correctement', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//           backgroundColor: AppColors.errorColor,
//           duration: const Duration(seconds: 3),
//         ),
//       );
//       return;
//     }

//     setState(() => _isLoading = true);
//     print('Enregistrement en cours...');
//     try {
//       print('Appel à DbService avec: adherentId=${widget.adherentId}, startDate=$_startDate, endDate=$_endDate, subscriptionType=$_subscriptionType, groupIds=$_selectedGroupIds');
//       await DbService().addSubscription(
//         adherentId: widget.adherentId,
//         startDate: _startDate!,
//         endDate: _endDate!,
//         subscriptionType: _subscriptionType!,
//         groupIds: _selectedGroupIds.toList(),
//       );
//       print('Enregistrement réussi');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Abonnement ajouté avec succès', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.successColor,
//             duration: const Duration(seconds: 2),
//           ),
//         );
//         Navigator.pop(context, true);
//       }
//     } catch (e) {
//       print('Erreur lors de l\'enregistrement: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur: $e', style: GoogleFonts.poppins(color: AppColors.white, fontSize: 12)),
//             backgroundColor: AppColors.errorColor,
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       }
//     } finally {
//       if (mounted) setState(() => _isLoading = false);
//       print('Chargement désactivé');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 600;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Ajouter un Abonnement',
//           style: GoogleFonts.poppins(
//             color: AppColors.white,
//             fontSize: isMobile ? 16 : 18,
//             fontWeight: FontWeight.w600,
//           ),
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
//           : RawKeyboardListener(
//               focusNode: FocusNode(),
//               autofocus: true,
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 300),
//                 decoration: BoxDecoration(gradient: AppColors.accentGradient),
//                 child: SingleChildScrollView(
//                   child: Padding(
//                     padding: EdgeInsets.all(isMobile ? 12.0 : 16.0),
//                     child: Form(
//                       key: _formKey,
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.stretch,
//                         children: [
//                           FadeTransition(
//                             opacity: _fadeAnimation,
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 300),
//                               curve: Curves.easeInOut,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(12),
//                                 color: AppColors.lightBackgroundColor.withOpacity(0.9),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: AppColors.shadowColor.withOpacity(0.2),
//                                     blurRadius: 6,
//                                     offset: const Offset(0, 3),
//                                   ),
//                                 ],
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'Adhérent: ${widget.adherent['nom']} ${widget.adherent['prenom']}',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: isMobile ? 14 : 16,
//                                         fontWeight: FontWeight.w500,
//                                         color: AppColors.textColor,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 12),
//                                     TextFormField(
//                                       readOnly: true,
//                                       decoration: InputDecoration(
//                                         labelText: 'Date de début *',
//                                         labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12),
//                                         suffixIcon: IconButton(
//                                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 18),
//                                           onPressed: () => _selectDate(true),
//                                         ),
//                                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                                         focusedBorder: OutlineInputBorder(
//                                           borderSide: BorderSide(color: AppColors.accentColor),
//                                           borderRadius: BorderRadius.circular(10),
//                                         ),
//                                         filled: true,
//                                         fillColor: AppColors.lightBackgroundColor,
//                                       ),
//                                       controller: TextEditingController(text: _startDate != null ? DateFormat('dd/MM/yyyy').format(_startDate!) : ''),
//                                       validator: (value) => _startDate == null ? 'Sélectionnez une date' : null,
//                                       style: GoogleFonts.poppins(fontSize: 12),
//                                     ),
//                                     const SizedBox(height: 12),
//                                     TextFormField(
//                                       readOnly: true,
//                                       decoration: InputDecoration(
//                                         labelText: 'Date de fin *',
//                                         labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12),
//                                         suffixIcon: IconButton(
//                                           icon: Icon(Icons.calendar_today, color: AppColors.accentColor, size: 18),
//                                           onPressed: () => _selectDate(false),
//                                         ),
//                                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                                         focusedBorder: OutlineInputBorder(
//                                           borderSide: BorderSide(color: AppColors.accentColor),
//                                           borderRadius: BorderRadius.circular(10),
//                                         ),
//                                         filled: true,
//                                         fillColor: AppColors.lightBackgroundColor,
//                                       ),
//                                       controller: TextEditingController(text: _endDate != null ? DateFormat('dd/MM/yyyy').format(_endDate!) : ''),
//                                       validator: (value) => _endDate == null ? 'Sélectionnez une date' : null,
//                                       style: GoogleFonts.poppins(fontSize: 12),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           FadeTransition(
//                             opacity: _fadeAnimation,
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 300),
//                               curve: Curves.easeInOut,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(12),
//                                 color: AppColors.lightBackgroundColor.withOpacity(0.9),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: AppColors.shadowColor.withOpacity(0.2),
//                                     blurRadius: 6,
//                                     offset: const Offset(0, 3),
//                                   ),
//                                 ],
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: DropdownButtonFormField<String>(
//                                   value: _subscriptionType,
//                                   items: _subscriptionTypes.map((type) {
//                                     return DropdownMenuItem<String>(
//                                       value: type,
//                                       child: Text(type, style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: 12)),
//                                     );
//                                   }).toList(),
//                                   onChanged: _isLoading
//                                       ? null
//                                       : (value) {
//                                           setState(() {
//                                             _subscriptionType = value;
//                                             if (_startDate != null) {
//                                               _endDate = _calculateEndDate(_startDate, value);
//                                             }
//                                             _animationController.forward(from: 0);
//                                           });
//                                         },
//                                   decoration: InputDecoration(
//                                     labelText: 'Type d\'abonnement *',
//                                     labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12),
//                                     prefixIcon: Icon(Icons.event, color: AppColors.accentColor, size: 18),
//                                     border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                                     focusedBorder: OutlineInputBorder(
//                                       borderSide: BorderSide(color: AppColors.accentColor),
//                                       borderRadius: BorderRadius.circular(10),
//                                     ),
//                                     filled: true,
//                                     fillColor: AppColors.lightBackgroundColor,
//                                   ),
//                                   validator: (value) => value == null ? 'Choisissez un type' : null,
//                                   style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: 12),
//                                   dropdownColor: AppColors.lightBackgroundColor,
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 12),
//                           FadeTransition(
//                             opacity: _fadeAnimation,
//                             child: AnimatedContainer(
//                               duration: const Duration(milliseconds: 300),
//                               curve: Curves.easeInOut,
//                               decoration: BoxDecoration(
//                                 borderRadius: BorderRadius.circular(12),
//                                 color: AppColors.lightBackgroundColor.withOpacity(0.9),
//                                 boxShadow: [
//                                   BoxShadow(
//                                     color: AppColors.shadowColor.withOpacity(0.2),
//                                     blurRadius: 6,
//                                     offset: const Offset(0, 3),
//                                   ),
//                                 ],
//                               ),
//                               child: Padding(
//                                 padding: const EdgeInsets.all(12.0),
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'Sélectionnez les groupes:',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: 12,
//                                         fontWeight: FontWeight.w500,
//                                         color: AppColors.textColor,
//                                       ),
//                                     ),
//                                     MultiSelectDialogField<String>(
//                                       items: _groups
//                                           .map((g) => MultiSelectItem<String>(g['id'] as String, g['nom'] as String))
//                                           .toList(),
//                                       initialValue: _selectedGroupIds.toList(),
//                                       title: Text('Groupes', style: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor)),
//                                       buttonText: Text(
//                                         'Sélectionnez les groupes',
//                                         style: GoogleFonts.poppins(fontSize: 12, color: AppColors.secondaryTextColor),
//                                       ),
//                                       decoration: BoxDecoration(
//                                         borderRadius: BorderRadius.circular(10),
//                                         border: Border.all(color: AppColors.accentColor),
//                                         color: Colors.transparent,
//                                       ),
//                                       chipDisplay: MultiSelectChipDisplay(
//                                         textStyle: GoogleFonts.poppins(fontSize: 12, color: AppColors.textColor),
//                                         chipColor: AppColors.accentColor.withOpacity(0.2),
//                                       ),
//                                       validator: (values) => (values == null || values.isEmpty) ? 'Sélectionnez au moins un groupe' : null,
//                                       onConfirm: (values) {
//                                         setState(() {
//                                           print('Selected groups: $values');
//                                           _selectedGroupIds = values.toSet();
//                                           print('Updated _selectedGroupIds: $_selectedGroupIds');
//                                           _animationController.forward(from: 0);
//                                         });
//                                       },
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           ),
//                           const SizedBox(height: 16),
//                           AnimatedContainer(
//                             duration: const Duration(milliseconds: 200),
//                             curve: Curves.easeInOut,
//                             decoration: BoxDecoration(
//                               color: AppColors.accentColor,
//                               borderRadius: BorderRadius.circular(10),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: AppColors.accentColor.withOpacity(_isLoading ? 0.3 : 0.6),
//                                   blurRadius: 8,
//                                   offset: const Offset(0, 3),
//                                 ),
//                               ],
//                             ),
//                             child: Material(
//                               color: Colors.transparent,
//                               child: InkWell(
//                                 borderRadius: BorderRadius.circular(10),
//                                 onTap: _isLoading ? null : _saveSubscription,
//                                 splashColor: AppColors.white.withOpacity(0.3),
//                                 highlightColor: AppColors.white.withOpacity(0.1),
//                                 child: Padding(
//                                   padding: const EdgeInsets.symmetric(vertical: 12),
//                                   child: Center(
//                                     child: _isLoading
//                                         ? const SizedBox(
//                                             width: 20,
//                                             height: 20,
//                                             child: CircularProgressIndicator(color: AppColors.white, strokeWidth: 2),
//                                           )
//                                         : Text(
//                                             'Enregistrer',
//                                             style: GoogleFonts.poppins(
//                                               fontSize: 12,
//                                               color: AppColors.white,
//                                               fontWeight: FontWeight.bold,
//                                             ),
//                                           ),
//                                   ),
//                                 ),
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//     );
//   }
// }






import 'package:aqa_app/Database_Service.dart';
import 'package:aqa_app/App_Colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:multi_select_flutter/multi_select_flutter.dart';

class AddSubscriptionPage extends StatefulWidget {
  final String adherentId;
  final Map<String, dynamic> adherent;

  const AddSubscriptionPage({required this.adherentId, required this.adherent, Key? key}) : super(key: key);

  @override
  _AddSubscriptionPageState createState() => _AddSubscriptionPageState();
}

class _AddSubscriptionPageState extends State<AddSubscriptionPage> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  DateTime? _startDate;
  DateTime? _endDate;
  String? _subscriptionType;
  Set<String> _selectedGroupIds = {};
  List<Map<String, dynamic>> _groups = [
    {'id': 'couche', 'nom': 'Couché'},
    {'id': 'decouche', 'nom': 'Découché'},
  ];
  bool _isLoading = true;

  final List<String> _subscriptionTypes = [
    'Starter 1 mois',
    'Silver 3 mois',
    'Gold 6 mois',
    'Diamond 9 mois',
  ];

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController, 
      curve: Curves.easeOutCubic
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));
    
    _initializeDateFormatting();
    _loadGroups();
    _startDate = DateTime.now();
    _endDate = _calculateEndDate(_startDate, _subscriptionTypes[0]);
    _subscriptionType = _subscriptionTypes[0];
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _initializeDateFormatting() async {
    try {
      await initializeDateFormatting('fr_FR', null);
      if (mounted) setState(() {});
    } catch (e) {
      print('Erreur lors de l\'initialisation des dates: $e');
      if (mounted) {
        _showErrorSnackBar('Erreur d\'initialisation des dates: $e');
      }
    }
  }

  Future<void> _loadGroups() async {
    try {
      final groups = await DbService().getAllGroupes() ?? _groups;
      if (mounted) {
        setState(() {
          _groups = groups.isNotEmpty ? groups : _groups;
          _isLoading = false;
        });
        _animationController.forward();
      }
    } catch (e) {
      print('Erreur lors du chargement des groupes: $e');
      if (mounted) {
        setState(() => _isLoading = false);
        _showErrorSnackBar('Erreur lors du chargement des groupes: $e');
        _animationController.forward();
      }
    }
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message, 
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 14)
        ),
        backgroundColor: Colors.red.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 4),
      ),
    );
  }

  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message, 
          style: GoogleFonts.poppins(color: Colors.white, fontSize: 14)
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _selectDate(bool isStartDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isStartDate ? (_startDate ?? DateTime.now()) : (_endDate ?? DateTime.now()),
      firstDate: DateTime(2025),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.accentColor,
              onPrimary: Colors.white,
              surface: Colors.white,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          _endDate = _calculateEndDate(picked, _subscriptionType);
        } else {
          _endDate = picked;
        }
      });
    }
  }

  DateTime? _calculateEndDate(DateTime? startDate, String? subscriptionType) {
    if (startDate == null || subscriptionType == null) return null;
    final monthsToAdd = {
      'Starter 1 mois': 1,
      'Silver 3 mois': 3,
      'Gold 6 mois': 6,
      'Diamond 9 mois': 9,
    }[subscriptionType] ?? 1;
    return DateTime(startDate.year, startDate.month + monthsToAdd, startDate.day);
  }

  Future<void> _saveSubscription() async {
    if (_formKey.currentState == null || 
        !_formKey.currentState!.validate() || 
        _startDate == null || 
        _endDate == null || 
        _subscriptionType == null || 
        _selectedGroupIds.isEmpty) {
      _showErrorSnackBar('Veuillez remplir tous les champs correctement');
      return;
    }

    setState(() => _isLoading = true);
    
    try {
      await DbService().addSubscription(
        adherentId: widget.adherentId,
        startDate: _startDate!,
        endDate: _endDate!,
        subscriptionType: _subscriptionType!,
        groupIds: _selectedGroupIds.toList(),
      );
      
      if (mounted) {
        _showSuccessSnackBar('Abonnement ajouté avec succès');
        Navigator.pop(context, true);
      }
    } catch (e) {
      print('Erreur lors de l\'enregistrement: $e');
      if (mounted) {
        _showErrorSnackBar('Erreur: $e');
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Widget _buildCard({required Widget child, EdgeInsets? padding}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: padding ?? const EdgeInsets.all(20),
        child: child,
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required String? value,
    required VoidCallback onTap,
    required String? Function(String?) validator,
    IconData? icon,
  }) {
    return TextFormField(
      readOnly: true,
      onTap: onTap,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(
          color: Colors.grey.shade600,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        suffixIcon: Icon(
          icon ?? Icons.calendar_today_outlined,
          color: AppColors.accentColor,
          size: 20,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.accentColor, width: 2),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      controller: TextEditingController(text: value ?? ''),
      validator: validator,
      style: GoogleFonts.poppins(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        color: Colors.grey.shade800,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;
    final horizontalPadding = isSmallScreen ? 16.0 : 24.0;

    return Scaffold(
      backgroundColor: Colors.grey.shade100,
      appBar: AppBar(
        title: Text(
          'Nouvel Abonnement',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: isSmallScreen ? 18 : 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.accentColor, AppColors.accentColor.withOpacity(0.8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
        centerTitle: true,
      ),
      body: _isLoading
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
                    'Chargement...',
                    style: GoogleFonts.poppins(
                      color: Colors.grey.shade600,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            )
          : SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: 20,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // En-tête avec informations de l'adhérent
                        _buildCard(
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: AppColors.accentColor.withOpacity(0.1),
                                child: Icon(
                                  Icons.person,
                                  color: AppColors.accentColor,
                                  size: 28,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Adhérent',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${widget.adherent['nom']} ${widget.adherent['prenom']}',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade800,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Sélection du type d'abonnement
                        _buildCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Type d\'abonnement',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              const SizedBox(height: 16),
                              DropdownButtonFormField<String>(
                                value: _subscriptionType,
                                items: _subscriptionTypes.map((type) {
                                  return DropdownMenuItem<String>(
                                    value: type,
                                    child: Text(
                                      type,
                                      style: GoogleFonts.poppins(
                                        color: Colors.grey.shade800,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _subscriptionType = value;
                                    if (_startDate != null) {
                                      _endDate = _calculateEndDate(_startDate, value);
                                    }
                                  });
                                },
                                decoration: InputDecoration(
                                  prefixIcon: Icon(
                                    Icons.workspace_premium,
                                    color: AppColors.accentColor,
                                    size: 20,
                                  ),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: AppColors.accentColor, width: 2),
                                  ),
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(color: Colors.grey.shade300),
                                  ),
                                  filled: true,
                                  fillColor: Colors.grey.shade50,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                ),
                                validator: (value) => value == null ? 'Choisissez un type' : null,
                                style: GoogleFonts.poppins(
                                  color: Colors.grey.shade800,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                                dropdownColor: Colors.white,
                              ),
                            ],
                          ),
                        ),

                        // Dates
                        _buildCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Période d\'abonnement',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildTextField(
                                label: 'Date de début',
                                value: _startDate != null ? DateFormat('dd/MM/yyyy').format(_startDate!) : null,
                                onTap: () => _selectDate(true),
                                validator: (value) => _startDate == null ? 'Sélectionnez une date' : null,
                                icon: Icons.today,
                              ),
                              const SizedBox(height: 16),
                              _buildTextField(
                                label: 'Date de fin',
                                value: _endDate != null ? DateFormat('dd/MM/yyyy').format(_endDate!) : null,
                                onTap: () => _selectDate(false),
                                validator: (value) => _endDate == null ? 'Sélectionnez une date' : null,
                                icon: Icons.event,
                              ),
                            ],
                          ),
                        ),

                        // Sélection des groupes
                        _buildCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Groupes',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              const SizedBox(height: 16),
                              MultiSelectDialogField<String>(
                                items: _groups
                                    .map((g) => MultiSelectItem<String>(g['id'] as String, g['nom'] as String))
                                    .toList(),
                                initialValue: _selectedGroupIds.toList(),
                                title: Text(
                                  'Sélectionner les groupes',
                                  style: GoogleFonts.poppins(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.grey.shade800,
                                  ),
                                ),
                                buttonText: Text(
                                  _selectedGroupIds.isEmpty 
                                      ? 'Sélectionner les groupes'
                                      : '${_selectedGroupIds.length} groupe(s) sélectionné(s)',
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    color: _selectedGroupIds.isEmpty 
                                        ? Colors.grey.shade600
                                        : Colors.grey.shade800,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey.shade300),
                                  color: Colors.grey.shade50,
                                ),
                                chipDisplay: MultiSelectChipDisplay(
                                  textStyle: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  chipColor: AppColors.accentColor,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                ),
                                validator: (values) => (values == null || values.isEmpty) 
                                    ? 'Sélectionnez au moins un groupe' 
                                    : null,
                                onConfirm: (values) {
                                  setState(() {
                                    _selectedGroupIds = values.toSet();
                                  });
                                },
                              ),
                            ],
                          ),
                        ),

                        // Bouton d'enregistrement
                        const SizedBox(height: 8),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _isLoading 
                                  ? [Colors.grey.shade400, Colors.grey.shade400]
                                  : [AppColors.accentColor, AppColors.accentColor.withOpacity(0.8)],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: (_isLoading ? Colors.grey.shade400 : AppColors.accentColor)
                                    .withOpacity(0.3),
                                blurRadius: 12,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            child: InkWell(
                              borderRadius: BorderRadius.circular(16),
                              onTap: _isLoading ? null : _saveSubscription,
                              child: Center(
                                child: _isLoading
                                    ? const SizedBox(
                                        width: 24,
                                        height: 24,
                                        child: CircularProgressIndicator(
                                          color: Colors.white,
                                          strokeWidth: 2.5,
                                        ),
                                      )
                                    : Text(
                                        'Enregistrer l\'abonnement',
                                        style: GoogleFonts.poppins(
                                          fontSize: 14,
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                              ),
                            ),
                          ),
                        ),

                        // Espace supplémentaire en bas
                        SizedBox(height: MediaQuery.of(context).viewInsets.bottom + 20),
                      ],
                    ),
                  ),
                ),
              ),
            ),
    );
  }
}