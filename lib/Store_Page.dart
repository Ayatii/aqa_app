// import 'package:aqa_app/Database_Service.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'app_colors.dart';

// class StorePage extends StatefulWidget {
//   const StorePage({super.key});

//   @override
//   _StorePageState createState() => _StorePageState();
// }

// class _StorePageState extends State<StorePage> {
//   final DbService _dbService = DbService();
//   List<Map<String, dynamic>> _articles = [];
//   List<Map<String, dynamic>> _filteredArticles = [];
//   String _selectedCategory = 'All';
//   final List<String> _categories = [
//     'All',
//     'Équipement de base',
//     'Entraînement',
//     'Compétition',
//     'Accessoires',
//     'Sécurité & enfants',
//   ];
//   bool _isLoading = true;
//   String? _whatsAppNumber;
//   final TextEditingController _whatsAppController = TextEditingController();
//   bool _isEditingWhatsApp = false;

//   // Form controllers for adding/editing articles
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _sizeController = TextEditingController();
//   final TextEditingController _targetAudienceController = TextEditingController();
//   final TextEditingController _priceController = TextEditingController();
//   final TextEditingController _photoUrlController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   final TextEditingController _brandController = TextEditingController();
//   final TextEditingController _colorsAvailableController = TextEditingController();
//   String _articleCategory = 'Équipement de base';
//   String _availability = 'En stock';
//   final List<String> _availabilityOptions = ['En stock', 'Rupture'];
//   final _formKey = GlobalKey<FormState>();

//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     setState(() => _isLoading = true);
//     try {
//       final articles = await _dbService.getAllArticles();
//       final settings = await _dbService.getSettings();
//       setState(() {
//         _articles = articles;
//         _filteredArticles = articles;
//         _whatsAppNumber = settings['whatsAppNumber'] ?? '';
//         _whatsAppController.text = _whatsAppNumber ?? '';
//         _isLoading = false;
//       });
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Erreur de chargement : $e', style: GoogleFonts.poppins()),
//           backgroundColor: AppColors.errorColor,
//         ),
//       );
//       setState(() => _isLoading = false);
//     }
//   }

//   void _filterArticles(String category) {
//     setState(() {
//       _selectedCategory = category;
//       if (category == 'All') {
//         _filteredArticles = _articles;
//       } else {
//         _filteredArticles = _articles.where((article) => article['category'] == category).toList();
//       }
//     });
//   }

//   Future<void> _updateWhatsAppNumber() async {
//     if (_formKey.currentState!.validate()) {
//       try {
//         await _dbService.updateSettings({'whatsAppNumber': _whatsAppController.text});
//         setState(() {
//           _whatsAppNumber = _whatsAppController.text;
//           _isEditingWhatsApp = false;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Numéro WhatsApp mis à jour !', style: GoogleFonts.poppins()),
//             backgroundColor: AppColors.successColor,
//           ),
//         );
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur : $e', style: GoogleFonts.poppins()),
//             backgroundColor: AppColors.errorColor,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _addOrEditArticle({Map<String, dynamic>? article}) async {
//     if (_formKey.currentState!.validate()) {
//       final newArticle = {
//         'name': _nameController.text,
//         'category': _articleCategory,
//         'size': _sizeController.text,
//         'targetAudience': _targetAudienceController.text,
//         'price': double.parse(_priceController.text),
//         'photoUrl': _photoUrlController.text,
//         'description': _descriptionController.text,
//         'brand': _brandController.text,
//         'availability': _availability,
//         'colorsAvailable': _colorsAvailableController.text,
//       };

//       try {
//         if (article == null) {
//           await _dbService.addArticle(newArticle);
//         } else {
//           await _dbService.updateArticle(article['id'], newArticle);
//         }
//         _loadData();
//         Navigator.pop(context);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               article == null ? 'Article ajouté !' : 'Article mis à jour !',
//               style: GoogleFonts.poppins(),
//             ),
//             backgroundColor: AppColors.successColor,
//           ),
//         );
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur : $e', style: GoogleFonts.poppins()),
//             backgroundColor: AppColors.errorColor,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _deleteArticle(String id) async {
//     try {
//       await _dbService.deleteArticle(id);
//       _loadData();
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Article supprimé !', style: GoogleFonts.poppins()),
//           backgroundColor: AppColors.successColor,
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Erreur : $e', style: GoogleFonts.poppins()),
//           backgroundColor: AppColors.errorColor,
//         ),
//       );
//     }
//   }

//   void _showAddEditDialog({Map<String, dynamic>? article}) {
//     if (article != null) {
//       _nameController.text = article['name'];
//       _articleCategory = article['category'];
//       _sizeController.text = article['size'];
//       _targetAudienceController.text = article['targetAudience'] ?? article['age'] ?? '';
//       _priceController.text = article['price'].toString();
//       _photoUrlController.text = article['photoUrl'] ?? '';
//       _descriptionController.text = article['description'] ?? '';
//       _brandController.text = article['brand'] ?? '';
//       _availability = article['availability'] ?? 'En stock';
//       _colorsAvailableController.text = article['colorsAvailable'] ?? '';
//     } else {
//       _nameController.clear();
//       _sizeController.clear();
//       _targetAudienceController.clear();
//       _priceController.clear();
//       _photoUrlController.clear();
//       _descriptionController.clear();
//       _brandController.clear();
//       _colorsAvailableController.clear();
//       _articleCategory = 'Équipement de base';
//       _availability = 'En stock';
//     }

//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           backgroundColor: AppColors.cardBackground,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//           title: Text(
//             article == null ? 'Ajouter un Article' : 'Modifier l\'Article',
//             style: GoogleFonts.poppins(
//               fontWeight: FontWeight.w600,
//               color: AppColors.white,
//             ),
//           ),
//           content: SingleChildScrollView(
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextFormField(
//                     controller: _nameController,
//                     decoration: InputDecoration(
//                       labelText: 'Nom de l\'article',
//                       labelStyle: TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer un nom';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   DropdownButtonFormField<String>(
//                     value: _articleCategory,
//                     decoration: InputDecoration(
//                       labelText: 'Catégorie',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     dropdownColor: AppColors.cardBackground,
//                     style: const TextStyle(color: AppColors.white),
//                     items: _categories
//                         .where((category) => category != 'All')
//                         .map((category) {
//                       return DropdownMenuItem(value: category, child: Text(category));
//                     }).toList(),
//                     onChanged: (value) {
//                       setState(() => _articleCategory = value!);
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _sizeController,
//                     decoration: InputDecoration(
//                       labelText: 'Taille',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer une taille';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _targetAudienceController,
//                     decoration: InputDecoration(
//                       labelText: 'Public ciblé',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer le public ciblé';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _priceController,
//                     decoration: InputDecoration(
//                       labelText: 'Prix',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     keyboardType: TextInputType.number,
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer un prix';
//                       }
//                       if (double.tryParse(value) == null) {
//                         return 'Veuillez entrer un prix valide';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _photoUrlController,
//                     decoration: InputDecoration(
//                       labelText: 'URL de la photo',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer une URL de photo';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _descriptionController,
//                     decoration: InputDecoration(
//                       labelText: 'Description',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     maxLines: 3,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer une description';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _brandController,
//                     decoration: InputDecoration(
//                       labelText: 'Marque',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer une marque';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   DropdownButtonFormField<String>(
//                     value: _availability,
//                     decoration: InputDecoration(
//                       labelText: 'Disponibilité',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     dropdownColor: AppColors.cardBackground,
//                     style: const TextStyle(color: AppColors.white),
//                     items: _availabilityOptions.map((option) {
//                       return DropdownMenuItem(value: option, child: Text(option));
//                     }).toList(),
//                     onChanged: (value) {
//                       setState(() => _availability = value!);
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _colorsAvailableController,
//                     decoration: InputDecoration(
//                       labelText: 'Couleurs disponibles (séparées par des virgules)',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer les couleurs disponibles';
//                       }
//                       return null;
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text(
//                 'Annuler',
//                 style: GoogleFonts.poppins(color: AppColors.secondaryTextColor),
//               ),
//             ),
//             ElevatedButton(
//               onPressed: () => _addOrEditArticle(article: article),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentColor,
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               ),
//               child: Text(
//                 article == null ? 'Ajouter' : 'Mettre à jour',
//                 style: GoogleFonts.poppins(color: AppColors.white),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 600;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Boutique',
//           style: GoogleFonts.poppins(
//             color: AppColors.white,
//             fontSize: isMobile ? 20 : 26,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.add, color: AppColors.white),
//             onPressed: () => _showAddEditDialog(),
//             tooltip: 'Ajouter un article',
//           ),
//         ],
//       ),
//       body: Container(
//         decoration: const BoxDecoration(gradient: AppColors.secondaryGradient),
//         child: _isLoading
//             ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//             : RefreshIndicator(
//                 onRefresh: _loadData,
//                 color: AppColors.accentColor,
//                 backgroundColor: AppColors.cardBackground,
//                 child: SingleChildScrollView(
//                   padding: EdgeInsets.all(isMobile ? 16 : 24),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // WhatsApp Number Section
//                       Card(
//                         elevation: 8,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//                         color: AppColors.cardBackground,
//                         child: Padding(
//                           padding: const EdgeInsets.all(16),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Flexible(
//                                     child: Text(
//                                       'Numéro WhatsApp pour Commandes',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: 18,
//                                         fontWeight: FontWeight.w600,
//                                         color: AppColors.white,
//                                       ),
//                                       softWrap: true,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   ),
//                                   IconButton(
//                                     icon: Icon(
//                                       _isEditingWhatsApp ? Icons.close : Icons.edit,
//                                       color: AppColors.accentColor,
//                                     ),
//                                     onPressed: () {
//                                       setState(() {
//                                         _isEditingWhatsApp = !_isEditingWhatsApp;
//                                         if (!_isEditingWhatsApp) {
//                                           _whatsAppController.text = _whatsAppNumber ?? '';
//                                         }
//                                       });
//                                     },
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 12),
//                               if (!_isEditingWhatsApp)
//                                 Text(
//                                   _whatsAppNumber?.isEmpty ?? true
//                                       ? 'Non défini'
//                                       : _whatsAppNumber!,
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 16,
//                                     color: AppColors.secondaryTextColor,
//                                   ),
//                                 ),
//                               if (_isEditingWhatsApp)
//                                 Form(
//                                   key: _formKey,
//                                   child: Column(
//                                     children: [
//                                       TextFormField(
//                                         controller: _whatsAppController,
//                                         decoration: InputDecoration(
//                                           labelText: 'Numéro WhatsApp',
//                                           labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                                           border: OutlineInputBorder(
//                                             borderRadius: BorderRadius.circular(12),
//                                             borderSide: const BorderSide(color: AppColors.dividerColor),
//                                           ),
//                                           enabledBorder: OutlineInputBorder(
//                                             borderRadius: BorderRadius.circular(12),
//                                             borderSide: const BorderSide(color: AppColors.dividerColor),
//                                           ),
//                                           focusedBorder: OutlineInputBorder(
//                                             borderRadius: BorderRadius.circular(12),
//                                             borderSide: const BorderSide(color: AppColors.accentColor),
//                                           ),
//                                         ),
//                                         keyboardType: TextInputType.phone,
//                                         style: const TextStyle(color: AppColors.white),
//                                         validator: (value) {
//                                           if (value == null || value.isEmpty) {
//                                             return 'Veuillez entrer un numéro';
//                                           }
//                                           if (!RegExp(r'^\+?[1-9]\d{1,14}$').hasMatch(value)) {
//                                             return 'Numéro invalide';
//                                           }
//                                           return null;
//                                         },
//                                       ),
//                                       const SizedBox(height: 12),
//                                       ElevatedButton(
//                                         onPressed: _updateWhatsAppNumber,
//                                         style: ElevatedButton.styleFrom(
//                                           backgroundColor: AppColors.accentColor,
//                                           shape: RoundedRectangleBorder(
//                                             borderRadius: BorderRadius.circular(12),
//                                           ),
//                                         ),
//                                         child: Text(
//                                           'Mettre à jour',
//                                           style: GoogleFonts.poppins(color: AppColors.white),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 24),
//                       // Category Filter
//                       Row(
//                         children: [
//                           Text(
//                             'Catégorie : ',
//                             style: GoogleFonts.poppins(
//                               fontSize: 18,
//                               fontWeight: FontWeight.w600,
//                               color: AppColors.white,
//                             ),
//                           ),
//                           const SizedBox(width: 12),
//                           DropdownButton<String>(
//                             value: _selectedCategory,
//                             dropdownColor: AppColors.cardBackground,
//                             items: _categories
//                                 .map((category) => DropdownMenuItem(
//                                       value: category,
//                                       child: Text(
//                                         category,
//                                         style: GoogleFonts.poppins(color: AppColors.white),
//                                       ),
//                                     ))
//                                 .toList(),
//                             onChanged: (value) => _filterArticles(value!),
//                             style: GoogleFonts.poppins(
//                               color: AppColors.white,
//                               fontSize: 16,
//                             ),
//                             icon: const Icon(Icons.arrow_drop_down, color: AppColors.accentColor),
//                             underline: Container(),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 24),
//                       // Articles List
//                       _filteredArticles.isEmpty
//                           ? Center(
//                               child: Text(
//                                 'Aucun article trouvé.',
//                                 style: GoogleFonts.poppins(
//                                   fontSize: 16,
//                                   color: AppColors.secondaryTextColor,
//                                 ),
//                               ),
//                             )
//                           : ListView.builder(
//                               shrinkWrap: true,
//                               physics: const NeverScrollableScrollPhysics(),
//                               itemCount: _filteredArticles.length,
//                               itemBuilder: (context, index) {
//                                 final article = _filteredArticles[index];
//                                 return Card(
//                                   elevation: 8,
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(20),
//                                   ),
//                                   color: AppColors.cardBackground,
//                                   margin: const EdgeInsets.symmetric(vertical: 12),
//                                   child: Padding(
//                                     padding: const EdgeInsets.all(16),
//                                     child: Row(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         // Article Image
//                                         ClipRRect(
//                                           borderRadius: BorderRadius.circular(12),
//                                           child: article['photoUrl'] != null &&
//                                                   article['photoUrl'].isNotEmpty
//                                               ? CachedNetworkImage(
//                                                   imageUrl: article['photoUrl'],
//                                                   width: isMobile ? 80 : 100,
//                                                   height: isMobile ? 80 : 100,
//                                                   fit: BoxFit.cover,
//                                                   placeholder: (context, url) =>
//                                                       const CircularProgressIndicator(
//                                                         color: AppColors.accentColor,
//                                                       ),
//                                                   errorWidget: (context, url, error) =>
//                                                       const Icon(
//                                                         Icons.broken_image,
//                                                         color: AppColors.errorColor,
//                                                       ),
//                                                 )
//                                               : Container(
//                                                   width: isMobile ? 80 : 100,
//                                                   height: isMobile ? 80 : 100,
//                                                   color: AppColors.dividerColor,
//                                                   child: const Icon(
//                                                     Icons.image,
//                                                     color: AppColors.secondaryTextColor,
//                                                   ),
//                                                 ),
//                                         ),
//                                         const SizedBox(width: 16),
//                                         // Article Details
//                                         Expanded(
//                                           child: Column(
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 article['name'],
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 18,
//                                                   fontWeight: FontWeight.w600,
//                                                   color: AppColors.white,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 4),
//                                               Text(
//                                                 'Catégorie: ${article['category']}',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   color: AppColors.secondaryTextColor,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Taille: ${article['size']} | Public ciblé: ${article['targetAudience']}',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   color: AppColors.secondaryTextColor,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Prix: ${article['price']} DZD',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   fontWeight: FontWeight.w600,
//                                                   color: AppColors.white,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Marque: ${article['brand']}',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   color: AppColors.secondaryTextColor,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Disponibilité: ${article['availability']}',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   color: AppColors.secondaryTextColor,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Couleurs disponibles: ${article['colorsAvailable']}',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   color: AppColors.secondaryTextColor,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 8),
//                                               Text(
//                                                 article['description'] ?? 'Aucune description disponible.',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   color: AppColors.secondaryTextColor,
//                                                   fontStyle: FontStyle.italic,
//                                                 ),
//                                                 maxLines: 3,
//                                                 overflow: TextOverflow.ellipsis,
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                         // Actions
//                                         Column(
//                                           mainAxisAlignment: MainAxisAlignment.center,
//                                           children: [
//                                             IconButton(
//                                               icon: const Icon(
//                                                 Icons.edit,
//                                                 color: AppColors.accentColor,
//                                               ),
//                                               onPressed: () =>
//                                                   _showAddEditDialog(article: article),
//                                             ),
//                                             IconButton(
//                                               icon: const Icon(
//                                                 Icons.delete,
//                                                 color: AppColors.errorColor,
//                                               ),
//                                               onPressed: () => _deleteArticle(article['id']),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 );
//                               },
//                             ),
//                     ],
//                   ),
//                 ),
//               ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _whatsAppController.dispose();
//     _nameController.dispose();
//     _sizeController.dispose();
//     _targetAudienceController.dispose();
//     _priceController.dispose();
//     _photoUrlController.dispose();
//     _descriptionController.dispose();
//     _brandController.dispose();
//     _colorsAvailableController.dispose();
//     super.dispose();
//   }
// }







// import 'package:aqa_app/Database_Service.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'app_colors.dart';

// class StorePage extends StatefulWidget {
//   const StorePage({super.key});

//   @override
//   _StorePageState createState() => _StorePageState();
// }

// class _StorePageState extends State<StorePage> {
//   final DbService _dbService = DbService();
//   List<Map<String, dynamic>> _articles = [];
//   bool _isLoading = true;
//   String? _whatsAppNumber;
//   final TextEditingController _whatsAppController = TextEditingController();
//   bool _isEditingWhatsApp = false;

//   // Form controllers for adding/editing articles
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _sizeController = TextEditingController();
//   final TextEditingController _targetAudienceController = TextEditingController();
//   final TextEditingController _priceController = TextEditingController();
//   final TextEditingController _photoUrlController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   final TextEditingController _brandController = TextEditingController();
//   final TextEditingController _colorsAvailableController = TextEditingController();
//   String _availability = 'En stock';
//   final List<String> _availabilityOptions = ['En stock', 'Rupture'];
//   String _targetAudience = 'Enfant'; // Default value for dropdown
//   final List<String> _targetAudienceOptions = ['Enfant', 'Homme', 'Femme','Mixte','Adulte'];
//   final _formKey = GlobalKey<FormState>();

//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     setState(() => _isLoading = true);
//     try {
//       final articles = await _dbService.getAllArticles();
//       final settings = await _dbService.getSettings();
//       setState(() {
//         _articles = articles;
//         _whatsAppNumber = settings['whatsAppNumber'] ?? '';
//         _whatsAppController.text = _whatsAppNumber ?? '';
//         _isLoading = false;
//       });
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Erreur de chargement : $e', style: GoogleFonts.poppins()),
//           backgroundColor: AppColors.errorColor,
//         ),
//       );
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _updateWhatsAppNumber() async {
//     if (_formKey.currentState!.validate()) {
//       try {
//         await _dbService.updateSettings({'whatsAppNumber': _whatsAppController.text});
//         setState(() {
//           _whatsAppNumber = _whatsAppController.text;
//           _isEditingWhatsApp = false;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Numéro WhatsApp mis à jour !', style: GoogleFonts.poppins()),
//             backgroundColor: AppColors.successColor,
//           ),
//         );
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur : $e', style: GoogleFonts.poppins()),
//             backgroundColor: AppColors.errorColor,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _addOrEditArticle({Map<String, dynamic>? article}) async {
//     if (_formKey.currentState!.validate()) {
//       final newArticle = {
//         'name': _nameController.text,
//         'size': _sizeController.text,
//         'targetAudience': _targetAudience,
//         'price': double.parse(_priceController.text),
//         'photoUrl': _photoUrlController.text,
//         'description': _descriptionController.text,
//         'brand': _brandController.text,
//         'availability': _availability,
//         'colorsAvailable': _colorsAvailableController.text,
//       };

//       try {
//         if (article == null) {
//           await _dbService.addArticle(newArticle);
//         } else {
//           await _dbService.updateArticle(article['id'], newArticle);
//         }
//         _loadData();
//         Navigator.pop(context);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               article == null ? 'Article ajouté !' : 'Article mis à jour !',
//               style: GoogleFonts.poppins(),
//             ),
//             backgroundColor: AppColors.successColor,
//           ),
//         );
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur : $e', style: GoogleFonts.poppins()),
//             backgroundColor: AppColors.errorColor,
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _deleteArticle(String id) async {
//     try {
//       await _dbService.deleteArticle(id);
//       _loadData();
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Article supprimé !', style: GoogleFonts.poppins()),
//           backgroundColor: AppColors.successColor,
//         ),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Erreur : $e', style: GoogleFonts.poppins()),
//           backgroundColor: AppColors.errorColor,
//         ),
//       );
//     }
//   }

//   void _showAddEditDialog({Map<String, dynamic>? article}) {
//     if (article != null) {
//       _nameController.text = article['name'];
//       _sizeController.text = article['size'];
//       _targetAudience = _targetAudienceOptions.contains(article['targetAudience'])
//           ? article['targetAudience']
//           : 'Enfant';
//       _priceController.text = article['price'].toString();
//       _photoUrlController.text = article['photoUrl'] ?? '';
//       _descriptionController.text = article['description'] ?? '';
//       _brandController.text = article['brand'] ?? '';
//       _availability = article['availability'] ?? 'En stock';
//       _colorsAvailableController.text = article['colorsAvailable'] ?? '';
//     } else {
//       _nameController.clear();
//       _sizeController.clear();
//       _targetAudience = 'Enfant';
//       _priceController.clear();
//       _photoUrlController.clear();
//       _descriptionController.clear();
//       _brandController.clear();
//       _colorsAvailableController.clear();
//       _availability = 'En stock';
//     }

//     showDialog(
//       context: context,
//       builder: (context) {
//         return AlertDialog(
//           backgroundColor: AppColors.cardBackground,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//           title: Text(
//             article == null ? 'Ajouter un Article' : 'Modifier l\'Article',
//             style: GoogleFonts.poppins(
//               fontWeight: FontWeight.w600,
//               color: AppColors.white,
//             ),
//           ),
//           content: SingleChildScrollView(
//             child: Form(
//               key: _formKey,
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 children: [
//                   TextFormField(
//                     controller: _nameController,
//                     decoration: InputDecoration(
//                       labelText: 'Nom de l\'article',
//                       labelStyle: TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer un nom';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   DropdownButtonFormField<String>(
//                     value: _targetAudience,
//                     decoration: InputDecoration(
//                       labelText: 'Public ciblé',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     dropdownColor: AppColors.cardBackground,
//                     style: const TextStyle(color: AppColors.white),
//                     items: _targetAudienceOptions.map((option) {
//                       return DropdownMenuItem(value: option, child: Text(option));
//                     }).toList(),
//                     onChanged: (value) {
//                       setState(() => _targetAudience = value!);
//                     },
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez sélectionner un public ciblé';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _sizeController,
//                     decoration: InputDecoration(
//                       labelText: 'Taille',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer une taille';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _colorsAvailableController,
//                     decoration: InputDecoration(
//                       labelText: 'Couleurs disponibles (séparées par des virgules)',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer les couleurs disponibles';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _photoUrlController,
//                     decoration: InputDecoration(
//                       labelText: 'URL de la photo',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer une URL de photo';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _descriptionController,
//                     decoration: InputDecoration(
//                       labelText: 'Description',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     maxLines: 3,
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer une description';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _brandController,
//                     decoration: InputDecoration(
//                       labelText: 'Marque',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer une marque';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   DropdownButtonFormField<String>(
//                     value: _availability,
//                     decoration: InputDecoration(
//                       labelText: 'Disponibilité',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     dropdownColor: AppColors.cardBackground,
//                     style: const TextStyle(color: AppColors.white),
//                     items: _availabilityOptions.map((option) {
//                       return DropdownMenuItem(value: option, child: Text(option));
//                     }).toList(),
//                     onChanged: (value) {
//                       setState(() => _availability = value!);
//                     },
//                   ),
//                   const SizedBox(height: 16),
//                   TextFormField(
//                     controller: _priceController,
//                     decoration: InputDecoration(
//                       labelText: 'Prix',
//                       labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.dividerColor),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: const BorderSide(color: AppColors.accentColor),
//                       ),
//                     ),
//                     keyboardType: TextInputType.number,
//                     style: const TextStyle(color: AppColors.white),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer un prix';
//                       }
//                       if (double.tryParse(value) == null) {
//                         return 'Veuillez entrer un prix valide';
//                       }
//                       return null;
//                     },
//                   ),
//                 ],
//               ),
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text(
//                 'Annuler',
//                 style: GoogleFonts.poppins(color: AppColors.secondaryTextColor),
//               ),
//             ),
//             ElevatedButton(
//               onPressed: () => _addOrEditArticle(article: article),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentColor,
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//               ),
//               child: Text(
//                 article == null ? 'Ajouter' : 'Mettre à jour',
//                 style: GoogleFonts.poppins(color: AppColors.white),
//               ),
//             ),
//           ],
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 600;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Boutique',
//           style: GoogleFonts.poppins(
//             color: AppColors.white,
//             fontSize: isMobile ? 20 : 26,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.add, color: AppColors.white),
//             onPressed: () => _showAddEditDialog(),
//             tooltip: 'Ajouter un article',
//           ),
//         ],
//       ),
//       body: Container(
//         decoration: const BoxDecoration(gradient: AppColors.secondaryGradient),
//         child: _isLoading
//             ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
//             : RefreshIndicator(
//                 onRefresh: _loadData,
//                 color: AppColors.accentColor,
//                 backgroundColor: AppColors.cardBackground,
//                 child: SingleChildScrollView(
//                   padding: EdgeInsets.all(isMobile ? 16 : 24),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       // WhatsApp Number Section
//                       Card(
//                         elevation: 8,
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//                         color: AppColors.cardBackground,
//                         child: Padding(
//                           padding: const EdgeInsets.all(16),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Row(
//                                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                                 children: [
//                                   Flexible(
//                                     child: Text(
//                                       'Numéro WhatsApp pour Commandes',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: 18,
//                                         fontWeight: FontWeight.w600,
//                                         color: AppColors.white,
//                                       ),
//                                       softWrap: true,
//                                       overflow: TextOverflow.ellipsis,
//                                     ),
//                                   ),
//                                   IconButton(
//                                     icon: Icon(
//                                       _isEditingWhatsApp ? Icons.close : Icons.edit,
//                                       color: AppColors.accentColor,
//                                     ),
//                                     onPressed: () {
//                                       setState(() {
//                                         _isEditingWhatsApp = !_isEditingWhatsApp;
//                                         if (!_isEditingWhatsApp) {
//                                           _whatsAppController.text = _whatsAppNumber ?? '';
//                                         }
//                                       });
//                                     },
//                                   ),
//                                 ],
//                               ),
//                               const SizedBox(height: 12),
//                               if (!_isEditingWhatsApp)
//                                 Text(
//                                   _whatsAppNumber?.isEmpty ?? true
//                                       ? 'Non défini'
//                                       : _whatsAppNumber!,
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 16,
//                                     color: AppColors.secondaryTextColor,
//                                   ),
//                                 ),
//                               if (_isEditingWhatsApp)
//                                 Form(
//                                   key: _formKey,
//                                   child: Column(
//                                     children: [
//                                       TextFormField(
//                                         controller: _whatsAppController,
//                                         decoration: InputDecoration(
//                                           labelText: 'Numéro WhatsApp',
//                                           labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//                                           border: OutlineInputBorder(
//                                             borderRadius: BorderRadius.circular(12),
//                                             borderSide: const BorderSide(color: AppColors.dividerColor),
//                                           ),
//                                           enabledBorder: OutlineInputBorder(
//                                             borderRadius: BorderRadius.circular(12),
//                                             borderSide: const BorderSide(color: AppColors.dividerColor),
//                                           ),
//                                           focusedBorder: OutlineInputBorder(
//                                             borderRadius: BorderRadius.circular(12),
//                                             borderSide: const BorderSide(color: AppColors.accentColor),
//                                           ),
//                                         ),
//                                         keyboardType: TextInputType.phone,
//                                         style: const TextStyle(color: AppColors.white),
//                                         validator: (value) {
//                                           if (value == null || value.isEmpty) {
//                                             return 'Veuillez entrer un numéro';
//                                           }
//                                           if (!RegExp(r'^\+?[1-9]\d{1,14}$').hasMatch(value)) {
//                                             return 'Numéro invalide';
//                                           }
//                                           return null;
//                                         },
//                                       ),
//                                       const SizedBox(height: 12),
//                                       ElevatedButton(
//                                         onPressed: _updateWhatsAppNumber,
//                                         style: ElevatedButton.styleFrom(
//                                           backgroundColor: AppColors.accentColor,
//                                           shape: RoundedRectangleBorder(
//                                             borderRadius: BorderRadius.circular(12),
//                                           ),
//                                         ),
//                                         child: Text(
//                                           'Mettre à jour',
//                                           style: GoogleFonts.poppins(color: AppColors.white),
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                                 ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       const SizedBox(height: 24),
//                       // Articles List
//                       _articles.isEmpty
//                           ? Center(
//                               child: Text(
//                                 'Aucun article trouvé.',
//                                 style: GoogleFonts.poppins(
//                                   fontSize: 16,
//                                   color: AppColors.secondaryTextColor,
//                                 ),
//                               ),
//                             )
//                           : ListView.builder(
//                               shrinkWrap: true,
//                               physics: const NeverScrollableScrollPhysics(),
//                               itemCount: _articles.length,
//                               itemBuilder: (context, index) {
//                                 final article = _articles[index];
//                                 return Card(
//                                   elevation: 8,
//                                   shape: RoundedRectangleBorder(
//                                     borderRadius: BorderRadius.circular(20),
//                                   ),
//                                   color: AppColors.cardBackground,
//                                   margin: const EdgeInsets.symmetric(vertical: 12),
//                                   child: Padding(
//                                     padding: const EdgeInsets.all(16),
//                                     child: Row(
//                                       crossAxisAlignment: CrossAxisAlignment.start,
//                                       children: [
//                                         // Article Image
//                                         ClipRRect(
//                                           borderRadius: BorderRadius.circular(12),
//                                           child: article['photoUrl'] != null &&
//                                                   article['photoUrl'].isNotEmpty
//                                               ? CachedNetworkImage(
//                                                   imageUrl: article['photoUrl'],
//                                                   width: isMobile ? 80 : 100,
//                                                   height: isMobile ? 80 : 100,
//                                                   fit: BoxFit.cover,
//                                                   placeholder: (context, url) =>
//                                                       const CircularProgressIndicator(
//                                                         color: AppColors.accentColor,
//                                                       ),
//                                                   errorWidget: (context, url, error) =>
//                                                       const Icon(
//                                                         Icons.broken_image,
//                                                         color: AppColors.errorColor,
//                                                       ),
//                                                 )
//                                               : Container(
//                                                   width: isMobile ? 80 : 100,
//                                                   height: isMobile ? 80 : 100,
//                                                   color: AppColors.dividerColor,
//                                                   child: const Icon(
//                                                     Icons.image,
//                                                     color: AppColors.secondaryTextColor,
//                                                   ),
//                                                 ),
//                                         ),
//                                         const SizedBox(width: 16),
//                                         // Article Details
//                                         Expanded(
//                                           child: Column(
//                                             crossAxisAlignment: CrossAxisAlignment.start,
//                                             children: [
//                                               Text(
//                                                 article['name'],
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 18,
//                                                   fontWeight: FontWeight.w600,
//                                                   color: AppColors.white,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 4),
//                                               Text(
//                                                 'Taille: ${article['size']} | Public ciblé: ${article['targetAudience']}',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   color: AppColors.secondaryTextColor,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Prix: ${article['price']} DZD',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   fontWeight: FontWeight.w600,
//                                                   color: AppColors.white,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Marque: ${article['brand']}',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   color: AppColors.secondaryTextColor,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Disponibilité: ${article['availability']}',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   color: AppColors.secondaryTextColor,
//                                                 ),
//                                               ),
//                                               Text(
//                                                 'Couleurs disponibles: ${article['colorsAvailable']}',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   color: AppColors.secondaryTextColor,
//                                                 ),
//                                               ),
//                                               const SizedBox(height: 8),
//                                               Text(
//                                                 article['description'] ?? 'Aucune description disponible.',
//                                                 style: GoogleFonts.poppins(
//                                                   fontSize: 14,
//                                                   color: AppColors.secondaryTextColor,
//                                                   fontStyle: FontStyle.italic,
//                                                 ),
//                                                 maxLines: 3,
//                                                 overflow: TextOverflow.ellipsis,
//                                               ),
//                                             ],
//                                           ),
//                                         ),
//                                         // Actions
//                                         Column(
//                                           mainAxisAlignment: MainAxisAlignment.center,
//                                           children: [
//                                             IconButton(
//                                               icon: const Icon(
//                                                 Icons.edit,
//                                                 color: AppColors.accentColor,
//                                               ),
//                                               onPressed: () =>
//                                                   _showAddEditDialog(article: article),
//                                             ),
//                                             IconButton(
//                                               icon: const Icon(
//                                                 Icons.delete,
//                                                 color: AppColors.errorColor,
//                                               ),
//                                               onPressed: () => _deleteArticle(article['id']),
//                                             ),
//                                           ],
//                                         ),
//                                       ],
//                                     ),
//                                   ),
//                                 );
//                               },
//                             ),
//                     ],
//                   ),
//                 ),
//               ),
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _whatsAppController.dispose();
//     _nameController.dispose();
//     _sizeController.dispose();
//     _targetAudienceController.dispose();
//     _priceController.dispose();
//     _photoUrlController.dispose();
//     _descriptionController.dispose();
//     _brandController.dispose();
//     _colorsAvailableController.dispose();
//     super.dispose();
//   }
// }




// import 'package:aqa_app/Database_Service.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:cached_network_image/cached_network_image.dart';
// import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
// import 'app_colors.dart';

// class StorePage extends StatefulWidget {
//   const StorePage({super.key});

//   @override
//   _StorePageState createState() => _StorePageState();
// }

// class _StorePageState extends State<StorePage> {
//   final DbService _dbService = DbService();
//   List<Map<String, dynamic>> _articles = [];
//   bool _isLoading = true;
//   String? _whatsAppNumber;
//   final TextEditingController _whatsAppController = TextEditingController();
//   bool _isEditingWhatsApp = false;

//   // Form controllers
//   final TextEditingController _nameController = TextEditingController();
//   final TextEditingController _sizeController = TextEditingController();
//   final TextEditingController _targetAudienceController = TextEditingController();
//   final TextEditingController _priceController = TextEditingController();
//   final TextEditingController _photoUrlController = TextEditingController();
//   final TextEditingController _descriptionController = TextEditingController();
//   final TextEditingController _brandController = TextEditingController();
//   final TextEditingController _colorsAvailableController = TextEditingController();
//   String _availability = 'En stock';
//   final List<String> _availabilityOptions = ['En stock', 'Rupture'];
//   String _targetAudience = 'Enfant';
//   final List<String> _targetAudienceOptions = ['Enfant', 'Homme', 'Femme','Mixte','Adulte'];
//   final _formKey = GlobalKey<FormState>();

//   @override
//   void initState() {
//     super.initState();
//     _loadData();
//   }

//   Future<void> _loadData() async {
//     setState(() => _isLoading = true);
//     try {
//       final articles = await _dbService.getAllArticles();
//       final settings = await _dbService.getSettings();
//       setState(() {
//         _articles = articles;
//         _whatsAppNumber = settings['whatsAppNumber'] ?? '';
//         _whatsAppController.text = _whatsAppNumber ?? '';
//         _isLoading = false;
//       });
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Erreur de chargement : $e', style: GoogleFonts.poppins()),
//           backgroundColor: AppColors.errorColor,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//         ),
//       );
//       setState(() => _isLoading = false);
//     }
//   }

//   Future<void> _updateWhatsAppNumber() async {
//     if (_formKey.currentState!.validate()) {
//       try {
//         await _dbService.updateSettings({'whatsAppNumber': _whatsAppController.text});
//         setState(() {
//           _whatsAppNumber = _whatsAppController.text;
//           _isEditingWhatsApp = false;
//         });
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Numéro WhatsApp mis à jour !', style: GoogleFonts.poppins()),
//             backgroundColor: AppColors.successColor,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           ),
//         );
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur : $e', style: GoogleFonts.poppins()),
//             backgroundColor: AppColors.errorColor,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _addOrEditArticle({Map<String, dynamic>? article}) async {
//     if (_formKey.currentState!.validate()) {
//       final newArticle = {
//         'name': _nameController.text,
//         'size': _sizeController.text,
//         'targetAudience': _targetAudience,
//         'price': double.parse(_priceController.text),
//         'photoUrl': _photoUrlController.text,
//         'description': _descriptionController.text,
//         'brand': _brandController.text,
//         'availability': _availability,
//         'colorsAvailable': _colorsAvailableController.text,
//       };

//       try {
//         if (article == null) {
//           await _dbService.addArticle(newArticle);
//         } else {
//           await _dbService.updateArticle(article['id'], newArticle);
//         }
//         _loadData();
//         Navigator.pop(context);
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text(
//               article == null ? 'Article ajouté !' : 'Article mis à jour !',
//               style: GoogleFonts.poppins(),
//             ),
//             backgroundColor: AppColors.successColor,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           ),
//         );
//       } catch (e) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur : $e', style: GoogleFonts.poppins()),
//             backgroundColor: AppColors.errorColor,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           ),
//         );
//       }
//     }
//   }

//   Future<void> _deleteArticle(String id) async {
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         backgroundColor: AppColors.cardBackground,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         title: Text(
//           'Confirmer la suppression',
//           style: GoogleFonts.poppins(
//             color: AppColors.white,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         content: Text(
//           'Êtes-vous sûr de vouloir supprimer cet article ?',
//           style: GoogleFonts.poppins(color: AppColors.secondaryTextColor),
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text(
//               'Annuler',
//               style: GoogleFonts.poppins(color: AppColors.secondaryTextColor),
//             ),
//           ),
//           ElevatedButton(
//             onPressed: () async {
//               Navigator.pop(context);
//               try {
//                 await _dbService.deleteArticle(id);
//                 _loadData();
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text('Article supprimé !', style: GoogleFonts.poppins()),
//                     backgroundColor: AppColors.successColor,
//                     behavior: SnackBarBehavior.floating,
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                   ),
//                 );
//               } catch (e) {
//                 ScaffoldMessenger.of(context).showSnackBar(
//                   SnackBar(
//                     content: Text('Erreur : $e', style: GoogleFonts.poppins()),
//                     backgroundColor: AppColors.errorColor,
//                     behavior: SnackBarBehavior.floating,
//                     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                   ),
//                 );
//               }
//             },
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.errorColor,
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             ),
//             child: Text(
//               'Supprimer',
//               style: GoogleFonts.poppins(color: AppColors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showAddEditDialog({Map<String, dynamic>? article}) {
//     if (article != null) {
//       _nameController.text = article['name'];
//       _sizeController.text = article['size'];
//       _targetAudience = _targetAudienceOptions.contains(article['targetAudience'])
//           ? article['targetAudience']
//           : 'Enfant';
//       _priceController.text = article['price'].toString();
//       _photoUrlController.text = article['photoUrl'] ?? '';
//       _descriptionController.text = article['description'] ?? '';
//       _brandController.text = article['brand'] ?? '';
//       _availability = article['availability'] ?? 'En stock';
//       _colorsAvailableController.text = article['colorsAvailable'] ?? '';
//     } else {
//       _nameController.clear();
//       _sizeController.clear();
//       _targetAudience = 'Enfant';
//       _priceController.clear();
//       _photoUrlController.clear();
//       _descriptionController.clear();
//       _brandController.clear();
//       _colorsAvailableController.clear();
//       _availability = 'En stock';
//     }

//     showDialog(
//       context: context,
//       builder: (context) {
//         return Dialog(
//           backgroundColor: AppColors.cardBackground,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
//           child: SingleChildScrollView(
//             child: Padding(
//               padding: const EdgeInsets.all(24),
//               child: Column(
//                 mainAxisSize: MainAxisSize.min,
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Text(
//                         article == null ? 'Ajouter un Article' : 'Modifier l\'Article',
//                         style: GoogleFonts.poppins(
//                           fontWeight: FontWeight.w600,
//                           fontSize: 20,
//                           color: AppColors.white,
//                         ),
//                       ),
//                       IconButton(
//                         icon: Icon(Icons.close, color: AppColors.secondaryTextColor),
//                         onPressed: () => Navigator.pop(context),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 20),
//                   Form(
//                     key: _formKey,
//                     child: Column(
//                       children: [
//                         _buildFormField(_nameController, 'Nom de l\'article', validator: (value) {
//                           if (value == null || value.isEmpty) return 'Veuillez entrer un nom';
//                           return null;
//                         }),
//                         const SizedBox(height: 16),
//                         _buildDropdownFormField(
//                           value: _targetAudience,
//                           label: 'Public ciblé',
//                           items: _targetAudienceOptions,
//                           onChanged: (value) => setState(() => _targetAudience = value!),
//                         ),
//                         const SizedBox(height: 16),
//                         _buildFormField(_sizeController, 'Taille', validator: (value) {
//                           if (value == null || value.isEmpty) return 'Veuillez entrer une taille';
//                           return null;
//                         }),
//                         const SizedBox(height: 16),
//                         _buildFormField(_colorsAvailableController, 'Couleurs disponibles (séparées par des virgules)'),
//                         const SizedBox(height: 16),
//                         _buildFormField(_photoUrlController, 'URL de la photo', validator: (value) {
//                           if (value == null || value.isEmpty) return 'Veuillez entrer une URL';
//                           return null;
//                         }),
//                         const SizedBox(height: 16),
//                         _buildFormField(_descriptionController, 'Description', maxLines: 3),
//                         const SizedBox(height: 16),
//                         _buildFormField(_brandController, 'Marque'),
//                         const SizedBox(height: 16),
//                         _buildDropdownFormField(
//                           value: _availability,
//                           label: 'Disponibilité',
//                           items: _availabilityOptions,
//                           onChanged: (value) => setState(() => _availability = value!),
//                         ),
//                         const SizedBox(height: 16),
//                         _buildFormField(_priceController, 'Prix', keyboardType: TextInputType.number, validator: (value) {
//                           if (value == null || value.isEmpty) return 'Veuillez entrer un prix';
//                           if (double.tryParse(value) == null) return 'Prix invalide';
//                           return null;
//                         }),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 24),
//                   SizedBox(
//                     width: double.infinity,
//                     child: ElevatedButton(
//                       onPressed: () => _addOrEditArticle(article: article),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.accentColor,
//                         padding: const EdgeInsets.symmetric(vertical: 16),
//                         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                         elevation: 2,
//                       ),
//                       child: Text(
//                         article == null ? 'Ajouter l\'article' : 'Mettre à jour',
//                         style: GoogleFonts.poppins(
//                           color: AppColors.white,
//                           fontWeight: FontWeight.w600,
//                           fontSize: 16,
//                         ),
//                       ),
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

//   Widget _buildFormField(TextEditingController controller, String label, {
//     TextInputType keyboardType = TextInputType.text,
//     int maxLines = 1,
//     String? Function(String?)? validator,
//   }) {
//     return TextFormField(
//       controller: controller,
//       keyboardType: keyboardType,
//       maxLines: maxLines,
//       style: GoogleFonts.poppins(color: AppColors.white),
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: AppColors.dividerColor.withOpacity(0.3)),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: AppColors.dividerColor.withOpacity(0.3)),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.accentColor),
//         ),
//         filled: true,
//         fillColor: AppColors.cardBackground.withOpacity(0.5),
//       ),
//       validator: validator,
//     );
//   }

//   Widget _buildDropdownFormField({
//     required String value,
//     required String label,
//     required List<String> items,
//     required Function(String?) onChanged,
//   }) {
//     return DropdownButtonFormField<String>(
//       value: value,
//       decoration: InputDecoration(
//         labelText: label,
//         labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor),
//         border: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: AppColors.dividerColor.withOpacity(0.3)),
//         ),
//         enabledBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: BorderSide(color: AppColors.dividerColor.withOpacity(0.3)),
//         ),
//         focusedBorder: OutlineInputBorder(
//           borderRadius: BorderRadius.circular(12),
//           borderSide: const BorderSide(color: AppColors.accentColor),
//         ),
//         filled: true,
//         fillColor: AppColors.cardBackground.withOpacity(0.5),
//       ),
//       dropdownColor: AppColors.cardBackground,
//       style: GoogleFonts.poppins(color: AppColors.white),
//       items: items.map((option) {
//         return DropdownMenuItem(
//           value: option,
//           child: Text(option),
//         );
//       }).toList(),
//       onChanged: onChanged,
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final isMobile = MediaQuery.of(context).size.width < 600;

//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Boutique',
//           style: GoogleFonts.poppins(
//             color: AppColors.white,
//             fontSize: isMobile ? 22 : 26,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//         flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//         actions: [
//           Container(
//             margin: const EdgeInsets.only(right: 8),
//             child: IconButton(
//               icon: Container(
//                 padding: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: AppColors.accentColor.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: const Icon(Icons.add, color: AppColors.white),
//               ),
//               onPressed: () => _showAddEditDialog(),
//               tooltip: 'Ajouter un article',
//             ),
//           ),
//         ],
//       ),
//       body: Container(
//         decoration: const BoxDecoration(gradient: AppColors.secondaryGradient),
//         child: _isLoading
//             ? const Center(
//                 child: CircularProgressIndicator(
//                   color: AppColors.accentColor,
//                   strokeWidth: 3,
//                 ),
//               )
//             : RefreshIndicator(
//                 onRefresh: _loadData,
//                 color: AppColors.accentColor,
//                 backgroundColor: AppColors.cardBackground,
//                 child: CustomScrollView(
//                   slivers: [
//                     SliverPadding(
//                       padding: EdgeInsets.all(isMobile ? 16 : 24),
//                       sliver: SliverList(
//                         delegate: SliverChildListDelegate([
//                           // WhatsApp Section
//                           _buildWhatsAppSection(),
//                           const SizedBox(height: 24),
                          
//                           // Header avec compteur
//                           _buildArticlesHeader(),
//                           const SizedBox(height: 16),
//                         ]),
//                       ),
//                     ),
                    
//                     // Articles Grid/List
//                     _articles.isEmpty
//                         ? SliverToBoxAdapter(
//                             child: Center(
//                               child: Padding(
//                                 padding: const EdgeInsets.all(40),
//                                 child: Column(
//                                   children: [
//                                     Icon(
//                                       Icons.inventory_2_outlined,
//                                       size: 80,
//                                       color: AppColors.secondaryTextColor.withOpacity(0.5),
//                                     ),
//                                     const SizedBox(height: 16),
//                                     Text(
//                                       'Aucun article disponible',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: 16,
//                                         color: AppColors.secondaryTextColor,
//                                       ),
//                                     ),
//                                     const SizedBox(height: 8),
//                                     Text(
//                                       'Commencez par ajouter votre premier article',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: 14,
//                                         color: AppColors.secondaryTextColor.withOpacity(0.7),
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ),
//                           )
//                         : SliverPadding(
//                             padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 24),
//                             sliver: isMobile ? _buildMobileList() : _buildDesktopGrid(),
//                           ),
//                   ],
//                 ),
//               ),
//       ),
//     );
//   }

//   Widget _buildWhatsAppSection() {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             AppColors.accentColor.withOpacity(0.1),
//             AppColors.cardBackground.withOpacity(0.3),
//         ]),
//         borderRadius: BorderRadius.circular(20),
//         border: Border.all(color: AppColors.accentColor.withOpacity(0.2)),
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: AppColors.successColor.withOpacity(0.2),
//                     borderRadius: BorderRadius.circular(12),
//                   ),
//                   child: Icon(Icons.phone, color: AppColors.successColor, size: 24),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Text(
//                     'Contact WhatsApp',
//                     style: GoogleFonts.poppins(
//                       fontSize: 18,
//                       fontWeight: FontWeight.w600,
//                       color: AppColors.white,
//                     ),
//                   ),
//                 ),
//                 _buildEditButton(),
//               ],
//             ),
//             const SizedBox(height: 16),
//             if (!_isEditingWhatsApp)
//               Text(
//                 _whatsAppNumber?.isEmpty ?? true
//                     ? 'Numéro non configuré'
//                     : _whatsAppNumber!,
//                 style: GoogleFonts.poppins(
//                   fontSize: 16,
//                   color: _whatsAppNumber?.isEmpty ?? true
//                       ? AppColors.errorColor
//                       : AppColors.successColor,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             if (_isEditingWhatsApp) _buildWhatsAppForm(),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildEditButton() {
//     return GestureDetector(
//       onTap: () {
//         setState(() {
//           _isEditingWhatsApp = !_isEditingWhatsApp;
//           if (!_isEditingWhatsApp) {
//             _whatsAppController.text = _whatsAppNumber ?? '';
//           }
//         });
//       },
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//         decoration: BoxDecoration(
//           color: _isEditingWhatsApp 
//               ? AppColors.errorColor.withOpacity(0.2)
//               : AppColors.accentColor.withOpacity(0.2),
//           borderRadius: BorderRadius.circular(8),
//           border: Border.all(color: AppColors.accentColor.withOpacity(0.3)),
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Icon(
//               _isEditingWhatsApp ? Icons.close : Icons.edit,
//               size: 16,
//               color: AppColors.accentColor,
//             ),
//             const SizedBox(width: 4),
//             Text(
//               _isEditingWhatsApp ? 'Annuler' : 'Modifier',
//               style: GoogleFonts.poppins(
//                 fontSize: 12,
//                 color: AppColors.accentColor,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildWhatsAppForm() {
//     return Column(
//       children: [
//         TextFormField(
//           controller: _whatsAppController,
//           style: GoogleFonts.poppins(color: AppColors.white),
//           decoration: InputDecoration(
//             hintText: '+213 XXX XX XX XX',
//             hintStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(color: AppColors.dividerColor.withOpacity(0.3)),
//             ),
//             filled: true,
//             fillColor: AppColors.cardBackground.withOpacity(0.5),
//           ),
//           keyboardType: TextInputType.phone,
//           validator: (value) {
//             if (value == null || value.isEmpty) return 'Veuillez entrer un numéro';
//             if (!RegExp(r'^\+?[1-9]\d{1,14}$').hasMatch(value)) return 'Numéro invalide';
//             return null;
//           },
//         ),
//         const SizedBox(height: 12),
//         SizedBox(
//           width: double.infinity,
//           child: ElevatedButton(
//             onPressed: _updateWhatsAppNumber,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.successColor,
//               padding: const EdgeInsets.symmetric(vertical: 12),
//               shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             ),
//             child: Text(
//               'Enregistrer',
//               style: GoogleFonts.poppins(
//                 color: AppColors.white,
//                 fontWeight: FontWeight.w600,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildArticlesHeader() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         // Text(
//         //   'Articles (${_articles.length})',
//         //   style: GoogleFonts.poppins(
//         //     fontSize: 20,
//         //     fontWeight: FontWeight.w600,
//         //     color: const Color.fromARGB(255, 24, 23, 23),
//         //   ),
//         // ),
//         Container(
//           padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//           decoration: BoxDecoration(
//             color: AppColors.accentColor.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(12),
//             border: Border.all(color: AppColors.accentColor.withOpacity(0.3)),
//           ),
//           child: Text(
//             '${_articles.length} article${_articles.length > 1 ? 's' : ''}',
//             style: GoogleFonts.poppins(
//               color: AppColors.accentColor,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildMobileList() {
//     return SliverList(
//       delegate: SliverChildBuilderDelegate(
//         (context, index) {
//           return AnimationConfiguration.staggeredList(
//             position: index,
//             duration: const Duration(milliseconds: 500),
//             child: SlideAnimation(
//               verticalOffset: 50.0,
//               child: FadeInAnimation(
//                 child: _buildArticleCard(_articles[index]),
//               ),
//             ),
//           );
//         },
//         childCount: _articles.length,
//       ),
//     );
//   }

//   Widget _buildDesktopGrid() {
//     return SliverGrid(
//       gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
//         crossAxisCount: 2,
//         crossAxisSpacing: 16,
//         mainAxisSpacing: 16,
//         childAspectRatio: 1.6,
//       ),
//       delegate: SliverChildBuilderDelegate(
//         (context, index) {
//           return AnimationConfiguration.staggeredGrid(
//             position: index,
//             duration: const Duration(milliseconds: 500),
//             columnCount: 2,
//             child: ScaleAnimation(
//               child: FadeInAnimation(
//                 child: _buildArticleCard(_articles[index]),
//               ),
//             ),
//           );
//         },
//         childCount: _articles.length,
//       ),
//     );
//   }

//   Widget _buildArticleCard(Map<String, dynamic> article) {
//     final isAvailable = article['availability'] == 'En stock';
    
//     return Container(
//       margin: const EdgeInsets.only(bottom: 12),
//       child: Card(
//         elevation: 4,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//         color: AppColors.cardBackground,
//         child: InkWell(
//           borderRadius: BorderRadius.circular(20),
//           onTap: () => _showAddEditDialog(article: article),
//           child: Padding(
//             padding: const EdgeInsets.all(16),
//             child: Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Image
//                 Stack(
//                   children: [
//                     ClipRRect(
//                       borderRadius: BorderRadius.circular(12),
//                       child: article['photoUrl'] != null && article['photoUrl'].isNotEmpty
//                           ? CachedNetworkImage(
//                               imageUrl: article['photoUrl'],
//                               width: 80,
//                               height: 80,
//                               fit: BoxFit.cover,
//                               placeholder: (context, url) => Container(
//                                 color: AppColors.dividerColor,
//                                 child: const Center(
//                                   child: CircularProgressIndicator(
//                                     color: AppColors.accentColor,
//                                     strokeWidth: 2,
//                                   ),
//                                 ),
//                               ),
//                               errorWidget: (context, url, error) => Container(
//                                 color: AppColors.dividerColor,
//                                 child: Icon(Icons.broken_image, color: AppColors.errorColor),
//                               ),
//                             )
//                           : Container(
//                               width: 80,
//                               height: 80,
//                               color: AppColors.dividerColor,
//                               child: Icon(Icons.image, color: AppColors.secondaryTextColor),
//                             ),
//                     ),
//                     if (!isAvailable)
//                       Positioned(
//                         top: 4,
//                         right: 4,
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
//                           decoration: BoxDecoration(
//                             color: AppColors.errorColor,
//                             borderRadius: BorderRadius.circular(6),
//                           ),
//                           child: Text(
//                             'Rupture',
//                             style: GoogleFonts.poppins(
//                               color: AppColors.white,
//                               fontSize: 10,
//                               fontWeight: FontWeight.w600,
//                             ),
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//                 const SizedBox(width: 16),
                
//                 // Details
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         children: [
//                           Expanded(
//                             child: Column(
//                               crossAxisAlignment: CrossAxisAlignment.start,
//                               children: [
//                                 Text(
//                                   article['name'],
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 16,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.white,
//                                   ),
//                                   maxLines: 2,
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                                 const SizedBox(height: 4),
//                                 Text(
//                                   article['brand'] ?? 'Sans marque',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 12,
//                                     color: AppColors.accentColor,
//                                     fontWeight: FontWeight.w500,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ),
//                           _buildArticleActions(article),
//                         ],
//                       ),
//                       const SizedBox(height: 8),
                      
//                       // Info chips
//                       Wrap(
//                         spacing: 8,
//                         runSpacing: 4,
//                         children: [
//                           _buildInfoChip('${article['price']} DZD', Icons.attach_money),
//                           _buildInfoChip(article['size'], Icons.straighten),
//                           _buildInfoChip(article['targetAudience'], Icons.people),
//                         ],
//                       ),
                      
//                       const SizedBox(height: 8),
                      
//                       // Description
//                       if (article['description'] != null && article['description'].isNotEmpty)
//                         Text(
//                           article['description'],
//                           style: GoogleFonts.poppins(
//                             fontSize: 12,
//                             color: AppColors.secondaryTextColor,
//                           ),
//                           maxLines: 2,
//                           overflow: TextOverflow.ellipsis,
//                         ),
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

//   Widget _buildArticleActions(Map<String, dynamic> article) {
//     return Row(
//       mainAxisSize: MainAxisSize.min,
//       children: [
//         IconButton(
//           icon: Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.accentColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Icon(Icons.edit, size: 18, color: AppColors.accentColor),
//           ),
//           onPressed: () => _showAddEditDialog(article: article),
//         ),
//         IconButton(
//           icon: Container(
//             padding: const EdgeInsets.all(6),
//             decoration: BoxDecoration(
//               color: AppColors.errorColor.withOpacity(0.1),
//               borderRadius: BorderRadius.circular(8),
//             ),
//             child: const Icon(Icons.delete, size: 18, color: AppColors.errorColor),
//           ),
//           onPressed: () => _deleteArticle(article['id']),
//         ),
//       ],
//     );
//   }

//   Widget _buildInfoChip(String text, IconData icon) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: AppColors.cardBackground.withOpacity(0.5),
//         borderRadius: BorderRadius.circular(8),
//       ),
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Icon(icon, size: 12, color: AppColors.secondaryTextColor),
//           const SizedBox(width: 4),
//           Text(
//             text,
//             style: GoogleFonts.poppins(
//               fontSize: 10,
//               color: AppColors.secondaryTextColor,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   @override
//   void dispose() {
//     _whatsAppController.dispose();
//     _nameController.dispose();
//     _sizeController.dispose();
//     _targetAudienceController.dispose();
//     _priceController.dispose();
//     _photoUrlController.dispose();
//     _descriptionController.dispose();
//     _brandController.dispose();
//     _colorsAvailableController.dispose();
//     super.dispose();
//   }
// }



import 'package:aqa_app/Database_Service.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'app_colors.dart';

class StorePage extends StatefulWidget {
  const StorePage({super.key});

  @override
  _StorePageState createState() => _StorePageState();
}

class _StorePageState extends State<StorePage> {
  final DbService _dbService = DbService();
  List<Map<String, dynamic>> _articles = [];
  List<Map<String, dynamic>> _filteredArticles = [];
  bool _isLoading = true;
  String? _whatsAppNumber;
  final TextEditingController _whatsAppController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  bool _isEditingWhatsApp = false;

  // Form controllers
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _sizeController = TextEditingController();
  final TextEditingController _priceController = TextEditingController();
  final TextEditingController _photoUrlController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _brandController = TextEditingController();
  final TextEditingController _colorsAvailableController = TextEditingController();
  String _availability = 'En stock';
  final List<String> _availabilityOptions = ['En stock', 'Rupture'];
  String _targetAudience = 'Enfant';
  final List<String> _targetAudienceOptions = ['Enfant', 'Homme', 'Femme', 'Mixte', 'Adulte'];
  final _formKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _loadData();
    _searchController.addListener(_filterArticles);
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      final articles = await _dbService.getAllArticles();
      final settings = await _dbService.getSettings();
      setState(() {
        _articles = articles;
        _filteredArticles = articles;
        _whatsAppNumber = settings['whatsAppNumber'] ?? '';
        _whatsAppController.text = _whatsAppNumber ?? '';
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur de chargement : $e', style: GoogleFonts.poppins(fontSize: 12)),
          backgroundColor: AppColors.errorColor,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      setState(() => _isLoading = false);
    }
  }

  void _filterArticles() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredArticles = _articles.where((article) {
        final name = article['name']?.toLowerCase() ?? '';
        final brand = article['brand']?.toLowerCase() ?? '';
        final description = article['description']?.toLowerCase() ?? '';
        return name.contains(query) || brand.contains(query) || description.contains(query);
      }).toList();
    });
  }

  Future<void> _updateWhatsAppNumber() async {
    if (_formKey.currentState!.validate()) {
      try {
        await _dbService.updateSettings({'whatsAppNumber': _whatsAppController.text});
        setState(() {
          _whatsAppNumber = _whatsAppController.text;
          _isEditingWhatsApp = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Numéro WhatsApp mis à jour !', style: GoogleFonts.poppins(fontSize: 12)),
            backgroundColor: AppColors.successColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e', style: GoogleFonts.poppins(fontSize: 12)),
            backgroundColor: AppColors.errorColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  Future<void> _addOrEditArticle({Map<String, dynamic>? article}) async {
    if (_formKey.currentState!.validate()) {
      final newArticle = {
        'name': _nameController.text,
        'size': _sizeController.text,
        'targetAudience': _targetAudience,
        'price': double.parse(_priceController.text),
        'photoUrl': _photoUrlController.text,
        'description': _descriptionController.text,
        'brand': _brandController.text,
        'availability': _availability,
        'colorsAvailable': _colorsAvailableController.text,
      };

      try {
        if (article == null) {
          await _dbService.addArticle(newArticle);
        } else {
          await _dbService.updateArticle(article['id'], newArticle);
        }
        _loadData();
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              article == null ? 'Article ajouté !' : 'Article mis à jour !',
              style: GoogleFonts.poppins(fontSize: 12),
            ),
            backgroundColor: AppColors.successColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur : $e', style: GoogleFonts.poppins(fontSize: 12)),
            backgroundColor: AppColors.errorColor,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }

  Future<void> _deleteArticle(String id) async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(
          'Confirmer la suppression',
          style: GoogleFonts.poppins(
            color: AppColors.textColor,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        content: Text(
          'Êtes-vous sûr de vouloir supprimer cet article ?',
          style: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Annuler',
              style: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _dbService.deleteArticle(id);
                _loadData();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Article supprimé !', style: GoogleFonts.poppins(fontSize: 12)),
                    backgroundColor: AppColors.successColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Erreur : $e', style: GoogleFonts.poppins(fontSize: 12)),
                    backgroundColor: AppColors.errorColor,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.errorColor,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              'Supprimer',
              style: GoogleFonts.poppins(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddEditDialog({Map<String, dynamic>? article}) {
    if (article != null) {
      _nameController.text = article['name'];
      _sizeController.text = article['size'];
      _targetAudience = _targetAudienceOptions.contains(article['targetAudience'])
          ? article['targetAudience']
          : 'Enfant';
      _priceController.text = article['price'].toString();
      _photoUrlController.text = article['photoUrl'] ?? '';
      _descriptionController.text = article['description'] ?? '';
      _brandController.text = article['brand'] ?? '';
      _availability = article['availability'] ?? 'En stock';
      _colorsAvailableController.text = article['colorsAvailable'] ?? '';
    } else {
      _nameController.clear();
      _sizeController.clear();
      _targetAudience = 'Enfant';
      _priceController.clear();
      _photoUrlController.clear();
      _descriptionController.clear();
      _brandController.clear();
      _colorsAvailableController.clear();
      _availability = 'En stock';
    }

    showDialog(
      context: context,
      builder: (context) {
        return Dialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        article == null ? 'Ajouter un Article' : 'Modifier l\'Article',
                        style: GoogleFonts.poppins(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: AppColors.textColor,
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: AppColors.secondaryTextColor, size: 20),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildFormField(_nameController, 'Nom de l\'article', validator: (value) {
                          if (value == null || value.isEmpty) return 'Veuillez entrer un nom';
                          return null;
                        }),
                        const SizedBox(height: 12),
                        _buildDropdownFormField(
                          value: _targetAudience,
                          label: 'Public ciblé',
                          items: _targetAudienceOptions,
                          onChanged: (value) => setState(() => _targetAudience = value!),
                        ),
                        const SizedBox(height: 12),
                        _buildFormField(_sizeController, 'Taille', validator: (value) {
                          if (value == null || value.isEmpty) return 'Veuillez entrer une taille';
                          return null;
                        }),
                        const SizedBox(height: 12),
                        _buildFormField(_colorsAvailableController, 'Couleurs disponibles'),
                        const SizedBox(height: 12),
                        _buildFormField(_photoUrlController, 'URL de la photo', validator: (value) {
                          if (value == null || value.isEmpty) return 'Veuillez entrer une URL';
                          return null;
                        }),
                        const SizedBox(height: 12),
                        _buildFormField(_descriptionController, 'Description', maxLines: 3),
                        const SizedBox(height: 12),
                        _buildFormField(_brandController, 'Marque'),
                        const SizedBox(height: 12),
                        _buildDropdownFormField(
                          value: _availability,
                          label: 'Disponibilité',
                          items: _availabilityOptions,
                          onChanged: (value) => setState(() => _availability = value!),
                        ),
                        const SizedBox(height: 12),
                        _buildFormField(_priceController, 'Prix', keyboardType: TextInputType.number, validator: (value) {
                          if (value == null || value.isEmpty) return 'Veuillez entrer un prix';
                          if (double.tryParse(value) == null) return 'Prix invalide';
                          return null;
                        }),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _addOrEditArticle(article: article),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.accentColor,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 1,
                      ),
                      child: Text(
                        article == null ? 'Ajouter l\'article' : 'Mettre à jour',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFormField(TextEditingController controller, String label, {
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: 12),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.dividerColor.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.dividerColor.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.accentColor, width: 1.5),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      validator: validator,
    );
  }

  Widget _buildDropdownFormField({
    required String value,
    required String label,
    required List<String> items,
    required Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.dividerColor.withOpacity(0.2)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: AppColors.dividerColor.withOpacity(0.2)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: AppColors.accentColor, width: 1.5),
        ),
        filled: true,
        fillColor: Colors.white.withOpacity(0.9),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      ),
      dropdownColor: Colors.white,
      style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: 12),
      items: items.map((option) {
        return DropdownMenuItem(
          value: option,
          child: Text(option, style: GoogleFonts.poppins(fontSize: 12)),
        );
      }).toList(),
      onChanged: onChanged,
    );
  }

  Widget _buildSearchBar() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: 12),
        decoration: InputDecoration(
          hintText: 'Rechercher un article...',
          hintStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12),
          prefixIcon: Icon(Icons.search, color: AppColors.accentColor, size: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          filled: true,
          fillColor: Colors.transparent,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'AQA Store',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontSize: isMobile ? 20 : 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.add, color: Colors.white, size: 20),
            ),
            onPressed: () => _showAddEditDialog(),
            tooltip: 'Ajouter un article',
          ),
        ],
        elevation: 0,
      ),
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.secondaryGradient),
        child: _isLoading
            ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.accentColor,
                  strokeWidth: 2,
                ),
              )
            : RefreshIndicator(
                onRefresh: _loadData,
                color: AppColors.accentColor,
                backgroundColor: Colors.white,
                child: CustomScrollView(
                  slivers: [
                    SliverPadding(
                      padding: EdgeInsets.all(isMobile ? 12 : 16),
                      sliver: SliverList(
                        delegate: SliverChildListDelegate([
                          _buildWhatsAppSection(),
                          const SizedBox(height: 12),
                          _buildSearchBar(),
                          const SizedBox(height: 12),
                          _buildArticlesHeader(),
                          const SizedBox(height: 12),
                        ]),
                      ),
                    ),
                    _filteredArticles.isEmpty
                        ? SliverToBoxAdapter(
                            child: Center(
                              child: Padding(
                                padding: const EdgeInsets.all(32),
                                child: Column(
                                  children: [
                                    Icon(
                                      Icons.inventory_2_outlined,
                                      size: 60,
                                      color: AppColors.secondaryTextColor.withOpacity(0.4),
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _searchController.text.isEmpty
                                          ? 'Aucun article disponible'
                                          : 'Aucun article trouvé',
                                      style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: AppColors.secondaryTextColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      _searchController.text.isEmpty
                                          ? 'Ajoutez votre premier article pour commencer'
                                          : 'Essayez un autre terme de recherche',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: AppColors.secondaryTextColor.withOpacity(0.6),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          )
                        : SliverPadding(
                            padding: EdgeInsets.symmetric(horizontal: isMobile ? 12 : 16),
                            sliver: isMobile ? _buildMobileList() : _buildDesktopGrid(),
                          ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildWhatsAppSection() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.95),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.successColor.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(Icons.phone, color: AppColors.successColor, size: 18),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Contact WhatsApp',
                    style: GoogleFonts.poppins(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor,
                    ),
                  ),
                ),
                _buildEditButton(),
              ],
            ),
            const SizedBox(height: 12),
            if (!_isEditingWhatsApp)
              Text(
                _whatsAppNumber?.isEmpty ?? true
                    ? 'Numéro non configuré'
                    : _whatsAppNumber!,
                style: GoogleFonts.poppins(
                  fontSize: 12,
                  color: _whatsAppNumber?.isEmpty ?? true
                      ? AppColors.errorColor
                      : AppColors.successColor,
                  fontWeight: FontWeight.w500,
                ),
              ),
            if (_isEditingWhatsApp) _buildWhatsAppForm(),
          ],
        ),
      ),
    );
  }

  Widget _buildEditButton() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _isEditingWhatsApp = !_isEditingWhatsApp;
          if (!_isEditingWhatsApp) {
            _whatsAppController.text = _whatsAppNumber ?? '';
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: _isEditingWhatsApp
              ? AppColors.errorColor.withOpacity(0.15)
              : AppColors.accentColor.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _isEditingWhatsApp ? Icons.close : Icons.edit,
              size: 14,
              color: AppColors.accentColor,
            ),
            const SizedBox(width: 4),
            Text(
              _isEditingWhatsApp ? 'Annuler' : 'Modifier',
              style: GoogleFonts.poppins(
                fontSize: 12,
                color: AppColors.accentColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWhatsAppForm() {
    return Column(
      children: [
        TextFormField(
          controller: _whatsAppController,
          style: GoogleFonts.poppins(color: AppColors.textColor, fontSize: 12),
          decoration: InputDecoration(
            hintText: '+213 XXX XX XX XX',
            hintStyle: GoogleFonts.poppins(color: AppColors.secondaryTextColor, fontSize: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AppColors.dividerColor.withOpacity(0.2)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: AppColors.dividerColor.withOpacity(0.2)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: const BorderSide(color: AppColors.accentColor, width: 1.5),
            ),
            filled: true,
            fillColor: Colors.white.withOpacity(0.9),
            contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          ),
          keyboardType: TextInputType.phone,
          validator: (value) {
            if (value == null || value.isEmpty) return 'Veuillez entrer un numéro';
            if (!RegExp(r'^\+?[1-9]\d{1,14}$').hasMatch(value)) return 'Numéro invalide';
            return null;
          },
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: _updateWhatsAppNumber,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.successColor,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              elevation: 1,
            ),
            child: Text(
              'Enregistrer',
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 12,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildArticlesHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Articles',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: const Color.fromARGB(255, 22, 22, 22),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: AppColors.accentColor.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            '${_filteredArticles.length} article${_filteredArticles.length > 1 ? 's' : ''}',
            style: GoogleFonts.poppins(
              color: AppColors.accentColor,
              fontWeight: FontWeight.w500,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMobileList() {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return AnimationConfiguration.staggeredList(
            position: index,
            duration: const Duration(milliseconds: 300),
            child: SlideAnimation(
              verticalOffset: 20.0,
              child: FadeInAnimation(
                child: _buildArticleCard(_filteredArticles[index], true),
              ),
            ),
          );
        },
        childCount: _filteredArticles.length,
      ),
    );
  }

  Widget _buildDesktopGrid() {
    return SliverGrid(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width < 900 ? 2 : 3,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
        childAspectRatio: 1.8,
      ),
      delegate: SliverChildBuilderDelegate(
        (context, index) {
          return AnimationConfiguration.staggeredGrid(
            position: index,
            duration: const Duration(milliseconds: 300),
            columnCount: MediaQuery.of(context).size.width < 900 ? 2 : 3,
            child: ScaleAnimation(
              scale: 0.98,
              child: FadeInAnimation(
                child: _buildArticleCard(_filteredArticles[index], false),
              ),
            ),
          );
        },
        childCount: _filteredArticles.length,
      ),
    );
  }

  Widget _buildArticleCard(Map<String, dynamic> article, bool isMobile) {
    final isAvailable = article['availability'] == 'En stock';

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        color: Colors.white.withOpacity(0.95),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => _showAddEditDialog(article: article),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(10),
                      child: article['photoUrl'] != null && article['photoUrl'].isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: article['photoUrl'],
                              width: isMobile ? 80 : 100,
                              height: isMobile ? 80 : 100,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: AppColors.dividerColor.withOpacity(0.3),
                                child: const Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.accentColor,
                                    strokeWidth: 2,
                                  ),
                                ),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: AppColors.dividerColor.withOpacity(0.3),
                                child: Icon(Icons.broken_image, color: AppColors.errorColor, size: 20),
                              ),
                            )
                          : Container(
                              width: isMobile ? 80 : 100,
                              height: isMobile ? 80 : 100,
                              color: AppColors.dividerColor.withOpacity(0.3),
                              child: Icon(Icons.image, color: AppColors.secondaryTextColor, size: 20),
                            ),
                    ),
                    if (!isAvailable)
                      Positioned(
                        top: 4,
                        right: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.errorColor,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Rupture',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  article['name'],
                                  style: GoogleFonts.poppins(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textColor,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  article['brand'] ?? 'Sans marque',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: AppColors.accentColor,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          _buildArticleActions(article),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _buildInfoChip('${article['price']} DZD', Icons.attach_money),
                          _buildInfoChip(article['size'], Icons.straighten),
                          _buildInfoChip(article['targetAudience'], Icons.people),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (article['description'] != null && article['description'].isNotEmpty)
                        Text(
                          article['description'],
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: AppColors.secondaryTextColor,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildArticleActions(Map<String, dynamic> article) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.accentColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.edit, size: 16, color: AppColors.accentColor),
          ),
          onPressed: () => _showAddEditDialog(article: article),
        ),
        IconButton(
          icon: Container(
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: AppColors.errorColor.withOpacity(0.15),
              borderRadius: BorderRadius.circular(6),
            ),
            child: const Icon(Icons.delete, size: 16, color: AppColors.errorColor),
          ),
          onPressed: () => _deleteArticle(article['id']),
        ),
      ],
    );
  }

  Widget _buildInfoChip(String text, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.dividerColor.withOpacity(0.2),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.secondaryTextColor),
          const SizedBox(width: 4),
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 10,
              color: AppColors.secondaryTextColor,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _whatsAppController.dispose();
    _searchController.dispose();
    _nameController.dispose();
    _sizeController.dispose();
    _priceController.dispose();
    _photoUrlController.dispose();
    _descriptionController.dispose();
    _brandController.dispose();
    _colorsAvailableController.dispose();
    super.dispose();
  }
}