// import 'package:aqa_app/database_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// class AppColors {
//   static const Color white = Color(0xFFFFFFFF);
//   static const Color primaryColor = Color(0xFF2C3E50);
//   static const Color secondaryColor = Color(0xFF455A64);
//   static const Color accentColor = Color(0xFF009688);
//   static const Color backgroundColor = Color(0xFFF5F5F5);
//   static const Color textColor = Color(0xFF212121);
//   static const Color secondaryTextColor = Color(0xFF757575);
//   static const Color lightBackgroundColor = Color(0xFFFFFFFF);

//   static final Gradient primaryGradient = LinearGradient(
//     colors: [primaryColor, secondaryColor],
//     begin: Alignment.topCenter,
//     end: Alignment.bottomCenter,
//   );
// }

// class AddAdherentPage extends StatefulWidget {
//   const AddAdherentPage({Key? key}) : super(key: key);

//   @override
//   _AddAdherentPageState createState() => _AddAdherentPageState();
// }

// class _AddAdherentPageState extends State<AddAdherentPage> with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _nomController = TextEditingController();
//   final _prenomController = TextEditingController();
//   final _matriculeController = TextEditingController();
//   final _telephoneController = TextEditingController();
//   final _emailController = TextEditingController();
//   final FocusNode _focusNode = FocusNode();

//   bool _isLoading = false;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 400),
//     );
//     _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
//     _animationController.forward();
//     _generateMatricule();
//   }

//   @override
//   void dispose() {
//     _nomController.dispose();
//     _prenomController.dispose();
//     _matriculeController.dispose();
//     _telephoneController.dispose();
//     _emailController.dispose();
//     _focusNode.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _generateMatricule() async {
//     try {
//       final count = await DbService().getAdherentsCount();
//       _matriculeController.text = 'A${(count + 1).toString().padLeft(4, '0')}';
//     } catch (e) {
//       _matriculeController.text = 'A0001';
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Erreur lors de la génération du matricule : $e', style: const TextStyle(color: AppColors.white)),
//           backgroundColor: Colors.red,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }
//   }

//   Future<void> _submitForm() async {
//     if (_formKey.currentState!.validate()) {
//       setState(() => _isLoading = true);

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: const [
//               CircularProgressIndicator(color: AppColors.white),
//               SizedBox(width: 10),
//               Text('Enregistrement en cours...', style: TextStyle(color: AppColors.white)),
//             ],
//           ),
//           backgroundColor: AppColors.accentColor,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           duration: const Duration(days: 1),
//         ),
//       );

//       try {
//         const password = "aqa123";
//         final adherentId = await DbService().createAdherentAccount(
//           email: _emailController.text.trim(),
//           password: password,
//           nom: _nomController.text.trim(),
//           prenom: _prenomController.text.trim(),
//           matricule: _matriculeController.text.trim(),
//           telephone: _telephoneController.text.trim().isEmpty ? null : _telephoneController.text.trim(),
//           createDefaultSubscription: true,
//         );

//         ScaffoldMessenger.of(context).hideCurrentSnackBar();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Row(
//               children: [
//                 const Icon(Icons.check_circle, color: AppColors.white),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     'Adhérent créé avec succès !\nEmail: ${_emailController.text.trim()}\nMot de passe: $password',
//                     style: const TextStyle(color: AppColors.white),
//                   ),
//                 ),
//               ],
//             ),
//             backgroundColor: AppColors.accentColor,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             duration: const Duration(seconds: 5),
//           ),
//         );

//         Navigator.pop(context, true);
//       } catch (e) {
//         ScaffoldMessenger.of(context).hideCurrentSnackBar();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur : $e', style: const TextStyle(color: AppColors.white)),
//             backgroundColor: Colors.red,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       } finally {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'Ajouter un Adhérent',
//           style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.white),
//         ),
//         flexibleSpace: Container(decoration: BoxDecoration(gradient: AppColors.primaryGradient)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: RawKeyboardListener(
//         focusNode: _focusNode,
//         autofocus: true,
//         onKey: (event) {
//           if (_isLoading) return;
//           if (event is RawKeyDownEvent && event.isControlPressed && event.isAltPressed && event.logicalKey == LogicalKeyboardKey.keyA) {
//             _submitForm();
//           }
//         },
//         child: Container(
//           color: AppColors.backgroundColor,
//           padding: const EdgeInsets.all(16),
//           child: Form(
//             key: _formKey,
//             child: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   FadeTransition(
//                     opacity: _fadeAnimation,
//                     child: Row(
//                       children: const [
//                         Icon(Icons.person_add, color: AppColors.accentColor, size: 28),
//                         SizedBox(width: 12),
//                         Text(
//                           'Nouvel Adhérent',
//                           style: TextStyle(
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.textColor,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _nomController,
//                     label: 'Nom *',
//                     icon: Icons.person,
//                     validator: (value) => value!.isEmpty ? 'Veuillez entrer un nom' : null,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _prenomController,
//                     label: 'Prénom *',
//                     icon: Icons.person_outline,
//                     validator: (value) => value!.isEmpty ? 'Veuillez entrer un prénom' : null,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _matriculeController,
//                     label: 'Matricule',
//                     icon: Icons.badge,
//                     enabled: false,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _telephoneController,
//                     label: 'Téléphone',
//                     icon: Icons.phone,
//                     keyboardType: TextInputType.phone,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _emailController,
//                     label: 'Email *',
//                     icon: Icons.email,
//                     keyboardType: TextInputType.emailAddress,
//                     validator: (value) {
//                       if (value!.isEmpty) return 'Veuillez entrer un email';
//                       if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
//                         return 'Veuillez entrer un email valide';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 24),
//                   Center(
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 200),
//                       decoration: BoxDecoration(
//                         color: AppColors.accentColor,
//                         borderRadius: BorderRadius.circular(12),
//                         boxShadow: [
//                           BoxShadow(
//                             color: AppColors.accentColor.withOpacity(_isLoading ? 0.3 : 0.6),
//                             blurRadius: 12,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: Material(
//                         color: Colors.transparent,
//                         child: InkWell(
//                           borderRadius: BorderRadius.circular(12),
//                           onTap: _isLoading ? null : _submitForm,
//                           splashColor: AppColors.white.withOpacity(0.3),
//                           child: Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 32),
//                             child: _isLoading
//                                 ? const SizedBox(
//                                     width: 24,
//                                     height: 24,
//                                     child: CircularProgressIndicator(
//                                       color: AppColors.white,
//                                       strokeWidth: 2.5,
//                                     ),
//                                   )
//                                 : Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: const [
//                                       Icon(Icons.save, color: AppColors.white, size: 20),
//                                       SizedBox(width: 8),
//                                       Text(
//                                         'Enregistrer (Ctrl+Alt+A)',
//                                         style: TextStyle(
//                                           fontSize: 16,
//                                           fontWeight: FontWeight.bold,
//                                           color: AppColors.white,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     String? Function(String?)? validator,
//     TextInputType? keyboardType,
//     bool enabled = true,
//   }) {
//     return FadeTransition(
//       opacity: _fadeAnimation,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 300),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//           color: AppColors.lightBackgroundColor,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.secondaryColor.withOpacity(0.2),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: TextFormField(
//           controller: controller,
//           decoration: InputDecoration(
//             labelText: label,
//             labelStyle: const TextStyle(color: AppColors.secondaryTextColor),
//             prefixIcon: Icon(icon, color: AppColors.accentColor),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: const BorderSide(color: AppColors.accentColor, width: 2),
//             ),
//             contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
//           ),
//           validator: validator,
//           keyboardType: keyboardType,
//           style: const TextStyle(color: AppColors.textColor),
//           enabled: enabled && !_isLoading,
//         ),
//       ),
//     );
//   }
// }





// import 'package:aqa_app/Adherent_Profile_Page.dart';
// import 'package:aqa_app/database_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// class AppColors {
//   static const Color white = Color(0xFFFFFFFF);
//   static const Color primaryColor = Color(0xFF2C3E50);
//   static const Color secondaryColor = Color(0xFF455A64);
//   static const Color accentColor = Color(0xFF009688);
//   static const Color alternativeAccent = Color(0xFFFFA726);
//   static const Color backgroundStart = Color(0xFFF5F5F5);
//   static const Color backgroundEnd = Color(0xFFFFFFFF);
//   static const Color textColor = Color(0xFF212121);
//   static const Color secondaryTextColor = Color(0xFF757575);
//   static const Color errorColor = Colors.redAccent;
//   static const Color successColor = Colors.green;
//   static const Color backgroundColor = Color(0xDDE9ECEC);
//   static const Color lightBackgroundColor = Color(0xFFFFFFFF);
//   static const Color cardBackground = Color(0xFF1E2728);
//   static const Color dividerColor = Color(0xFF37474F);
//   static const Color shadowColor = Color(0xFF000000);

//   static const Gradient primaryGradient = LinearGradient(
//     colors: [primaryColor, secondaryColor],
//     begin: Alignment.topCenter,
//     end: Alignment.bottomCenter,
//   );

//   static const Gradient secondaryGradient = LinearGradient(
//     colors: [backgroundStart, backgroundEnd],
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//   );

//   static const Gradient accentGradient = LinearGradient(
//     colors: [accentColor, alternativeAccent],
//     begin: Alignment.centerLeft,
//     end: Alignment.centerRight,
//   );
// }

// class AddAdherentPage extends StatefulWidget {
//   const AddAdherentPage({Key? key}) : super(key: key);

//   @override
//   _AddAdherentPageState createState() => _AddAdherentPageState();
// }

// class _AddAdherentPageState extends State<AddAdherentPage> with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _nomController = TextEditingController();
//   final _prenomController = TextEditingController();
//   final _matriculeController = TextEditingController();
//   final _telephoneController = TextEditingController();
//   final _emailController = TextEditingController();
//   final FocusNode _focusNode = FocusNode();

//   bool _isLoading = false;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 400),
//     );
//     _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
//     _animationController.forward();
//     _generateMatricule();
//   }

//   @override
//   void dispose() {
//     _nomController.dispose();
//     _prenomController.dispose();
//     _matriculeController.dispose();
//     _telephoneController.dispose();
//     _emailController.dispose();
//     _focusNode.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _generateMatricule() async {
//     try {
//       final count = await DbService().getAdherentsCount();
//       _matriculeController.text = 'A${(count + 1).toString().padLeft(4, '0')}';
//     } catch (e) {
//       _matriculeController.text = 'A0001';
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Erreur lors de la génération du matricule : $e', style: const TextStyle(color: AppColors.white)),
//           backgroundColor: AppColors.errorColor,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }
//   }

//   Future<void> _submitForm() async {
//     if (_formKey.currentState!.validate()) {
//       setState(() => _isLoading = true);

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: const [
//               CircularProgressIndicator(color: AppColors.white),
//               SizedBox(width: 10),
//               Text('Enregistrement en cours...', style: TextStyle(color: AppColors.white)),
//             ],
//           ),
//           backgroundColor: AppColors.accentColor,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           duration: const Duration(days: 1),
//         ),
//       );

//       try {
//         const password = "aqa123";
//         final adherentId = await DbService().createAdherentAccount(
//           email: _emailController.text.trim(),
//           password: password,
//           nom: _nomController.text.trim(),
//           prenom: _prenomController.text.trim(),
//           matricule: _matriculeController.text.trim(),
//           telephone: _telephoneController.text.trim().isEmpty ? null : _telephoneController.text.trim(),
//           createDefaultSubscription: true,
//         );

//         ScaffoldMessenger.of(context).hideCurrentSnackBar();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Row(
//               children: [
//                 const Icon(Icons.check_circle, color: AppColors.white),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     'Adhérent créé avec succès !\nEmail: ${_emailController.text.trim()}\nMot de passe: $password',
//                     style: const TextStyle(color: AppColors.white),
//                   ),
//                 ),
//               ],
//             ),
//             backgroundColor: AppColors.successColor,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             duration: const Duration(seconds: 5),
//           ),
//         );

//         // Récupérer les données de l'adhérent créé
//         final adherent = await DbService().getAdherentById(adherentId);
//         if (adherent != null) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => AdherentProfilePage(adherentId: adherentId, adherent: adherent),
//             ),
//           );
//         } else {
//           Navigator.pop(context, true);
//         }
//       } catch (e) {
//         ScaffoldMessenger.of(context).hideCurrentSnackBar();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur : $e', style: const TextStyle(color: AppColors.white)),
//             backgroundColor: AppColors.errorColor,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       } finally {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text(
//           'Ajouter un Adhérent',
//           style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.white),
//         ),
//         flexibleSpace: Container(decoration: BoxDecoration(gradient: AppColors.primaryGradient)),
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: RawKeyboardListener(
//         focusNode: _focusNode,
//         autofocus: true,
//         onKey: (event) {
//           if (_isLoading) return;
//           if (event is RawKeyDownEvent && event.isControlPressed && event.isAltPressed && event.logicalKey == LogicalKeyboardKey.keyA) {
//             _submitForm();
//           }
//         },
//         child: Container(
//           color: AppColors.backgroundColor,
//           padding: const EdgeInsets.all(16),
//           child: Form(
//             key: _formKey,
//             child: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   FadeTransition(
//                     opacity: _fadeAnimation,
//                     child: Row(
//                       children: const [
//                         Icon(Icons.person_add, color: AppColors.accentColor, size: 28),
//                         SizedBox(width: 12),
//                         Text(
//                           'Nouvel Adhérent',
//                           style: TextStyle(
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.textColor,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _nomController,
//                     label: 'Nom *',
//                     icon: Icons.person,
//                     validator: (value) => value!.isEmpty ? 'Veuillez entrer un nom' : null,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _prenomController,
//                     label: 'Prénom *',
//                     icon: Icons.person_outline,
//                     validator: (value) => value!.isEmpty ? 'Veuillez entrer un prénom' : null,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _matriculeController,
//                     label: 'Matricule',
//                     icon: Icons.badge,
//                     enabled: false,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _telephoneController,
//                     label: 'Téléphone',
//                     icon: Icons.phone,
//                     keyboardType: TextInputType.phone,
//                   ),
//                   const SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _emailController,
//                     label: 'Email *',
//                     icon: Icons.email,
//                     keyboardType: TextInputType.emailAddress,
//                     validator: (value) {
//                       if (value!.isEmpty) return 'Veuillez entrer un email';
//                       if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
//                         return 'Veuillez entrer un email valide';
//                       }
//                       return null;
//                     },
//                   ),
//                   const SizedBox(height: 24),
//                   Center(
//                     child: AnimatedContainer(
//                       duration: const Duration(milliseconds: 200),
//                       decoration: BoxDecoration(
//                         gradient: AppColors.accentGradient,
//                         borderRadius: BorderRadius.circular(12),
//                         boxShadow: [
//                           BoxShadow(
//                             color: AppColors.accentColor.withOpacity(_isLoading ? 0.3 : 0.6),
//                             blurRadius: 12,
//                             offset: const Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: Material(
//                         color: Colors.transparent,
//                         child: InkWell(
//                           borderRadius: BorderRadius.circular(12),
//                           onTap: _isLoading ? null : _submitForm,
//                           splashColor: AppColors.white.withOpacity(0.3),
//                           child: Padding(
//                             padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 32),
//                             child: _isLoading
//                                 ? const SizedBox(
//                                     width: 24,
//                                     height: 24,
//                                     child: CircularProgressIndicator(
//                                       color: AppColors.white,
//                                       strokeWidth: 2.5,
//                                     ),
//                                   )
//                                 : Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: const [
//                                       Icon(Icons.save, color: AppColors.white, size: 20),
//                                       SizedBox(width: 8),
//                                       Text(
//                                         'Enregistrer (Ctrl+Alt+A)',
//                                         style: TextStyle(
//                                           fontSize: 16,
//                                           fontWeight: FontWeight.bold,
//                                           color: AppColors.white,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     String? Function(String?)? validator,
//     TextInputType? keyboardType,
//     bool enabled = true,
//   }) {
//     return FadeTransition(
//       opacity: _fadeAnimation,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 300),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//           color: AppColors.lightBackgroundColor,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 8,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: TextFormField(
//           controller: controller,
//           decoration: InputDecoration(
//             labelText: label,
//             labelStyle: TextStyle(color: AppColors.secondaryTextColor),
//             prefixIcon: Icon(icon, color: AppColors.accentColor),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(color: AppColors.accentColor, width: 2),
//             ),
//             contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
//           ),
//           validator: validator,
//           keyboardType: keyboardType,
//           style: TextStyle(color: AppColors.textColor),
//           enabled: enabled && !_isLoading,
//         ),
//       ),
//     );
//   }
// }




////// new
///
///
///
///
///
///



// import 'package:aqa_app/Adherent_Profile_Page.dart';
// import 'package:aqa_app/database_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// class AppColors {
//   static const Color white = Color(0xFFFFFFFF);
//   static const Color primaryColor = Color(0xFF2C3E50);
//   static const Color secondaryColor = Color(0xFF455A64);
//   static const Color accentColor = Color(0xFF009688);
//   static const Color alternativeAccent = Color(0xFFFFA726);
//   static const Color backgroundStart = Color(0xFFF5F5F5);
//   static const Color backgroundEnd = Color(0xFFFFFFFF);
//   static const Color textColor = Color(0xFF212121);
//   static const Color secondaryTextColor = Color(0xFF757575);
//   static const Color errorColor = Colors.redAccent;
//   static const Color successColor = Colors.green;
//   static const Color backgroundColor = Color(0xDDE9ECEC);
//   static const Color lightBackgroundColor = Color(0xFFFFFFFF);
//   static const Color cardBackground = Color(0xFF1E2728);
//   static const Color dividerColor = Color(0xFF37474F);
//   static const Color shadowColor = Color(0xFF000000);

//   static const Gradient primaryGradient = LinearGradient(
//     colors: [primaryColor, secondaryColor],
//     begin: Alignment.topCenter,
//     end: Alignment.bottomCenter,
//   );

//   static const Gradient secondaryGradient = LinearGradient(
//     colors: [backgroundStart, backgroundEnd],
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//   );

//   static const Gradient accentGradient = LinearGradient(
//     colors: [accentColor, alternativeAccent],
//     begin: Alignment.centerLeft,
//     end: Alignment.centerRight,
//   );
// }

// class AddAdherentPage extends StatefulWidget {
//   const AddAdherentPage({Key? key}) : super(key: key);

//   @override
//   _AddAdherentPageState createState() => _AddAdherentPageState();
// }

// class _AddAdherentPageState extends State<AddAdherentPage> with SingleTickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _nomController = TextEditingController();
//   final _prenomController = TextEditingController();
//   final _matriculeController = TextEditingController();
//   final _telephoneController = TextEditingController();
//   final _emailController = TextEditingController();
//   final FocusNode _focusNode = FocusNode();

//   bool _isLoading = false;
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 400),
//     );
//     _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeInOut);
//     _animationController.forward();
//     _generateMatricule();
//   }

//   @override
//   void dispose() {
//     _nomController.dispose();
//     _prenomController.dispose();
//     _matriculeController.dispose();
//     _telephoneController.dispose();
//     _emailController.dispose();
//     _focusNode.dispose();
//     _animationController.dispose();
//     super.dispose();
//   }

//   Future<void> _generateMatricule() async {
//     try {
//       final dbService = DbService();
//       final count = await dbService.getAdherentsCount();
//       print('Nombre d\'adhérents existants: $count');
//       final newMatriculeNumber = count + 1;
//       _matriculeController.text = 'A${newMatriculeNumber.toString().padLeft(4, '0')}';
//       print('Nouveau matricule généré: ${_matriculeController.text}');
//     } catch (e) {
//       _matriculeController.text = 'A0001';
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Erreur lors de la génération du matricule : $e', style: TextStyle(color: AppColors.white)),
//           backgroundColor: AppColors.errorColor,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           duration: const Duration(seconds: 3),
//         ),
//       );
//     }
//   }

//   Future<void> _submitForm() async {
//     if (_formKey.currentState!.validate()) {
//       setState(() => _isLoading = true);

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Row(
//             children: const [
//               CircularProgressIndicator(color: AppColors.white),
//               SizedBox(width: 10),
//               Text('Enregistrement en cours...', style: TextStyle(color: AppColors.white)),
//             ],
//           ),
//           backgroundColor: AppColors.accentColor,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//           duration: const Duration(days: 1),
//         ),
//       );

//       try {
//         const password = "aqa123";
//         final dbService = DbService();
//         final adherentId = await dbService.createAdherentAccount(
//           email: _emailController.text.trim(),
//           password: password,
//           nom: _nomController.text.trim(),
//           prenom: _prenomController.text.trim(),
//           matricule: _matriculeController.text.trim(),
//           telephone: _telephoneController.text.trim().isEmpty ? null : _telephoneController.text.trim(),
//           createDefaultSubscription: true,
//         );

//         ScaffoldMessenger.of(context).hideCurrentSnackBar();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Row(
//               children: [
//                 const Icon(Icons.check_circle, color: AppColors.white),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Text(
//                     'Adhérent créé avec succès !\nEmail: ${_emailController.text.trim()}\nMot de passe: $password',
//                     style: TextStyle(color: AppColors.white),
//                   ),
//                 ),
//               ],
//             ),
//             backgroundColor: AppColors.successColor,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             duration: const Duration(seconds: 5),
//           ),
//         );

//         final adherent = await dbService.getAdherentById(adherentId);
//         if (adherent != null) {
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(
//               builder: (context) => AdherentProfilePage(adherentId: adherentId, adherent: adherent),
//             ),
//           );
//         } else {
//           Navigator.pop(context, true);
//         }
//       } catch (e) {
//         ScaffoldMessenger.of(context).hideCurrentSnackBar();
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur : $e', style: TextStyle(color: AppColors.white)),
//             backgroundColor: AppColors.errorColor,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//             duration: const Duration(seconds: 3),
//           ),
//         );
//       } finally {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(
//           'Ajouter un Adhérent',
//           style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.white),
//         ),
//         flexibleSpace: Container(decoration: BoxDecoration(gradient: AppColors.primaryGradient)),
//         leading: IconButton(
//           icon: Icon(Icons.arrow_back, color: AppColors.white),
//           onPressed: () => Navigator.pop(context),
//         ),
//       ),
//       body: RawKeyboardListener(
//         focusNode: _focusNode,
//         autofocus: true,
//         onKey: (event) {
//           if (_isLoading) return;
//           if (event is RawKeyDownEvent && event.isControlPressed && event.isAltPressed && event.logicalKey == LogicalKeyboardKey.keyA) {
//             _submitForm();
//           }
//         },
//         child: Container(
//           color: AppColors.backgroundColor,
//           padding: EdgeInsets.all(16),
//           child: Form(
//             key: _formKey,
//             child: SingleChildScrollView(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   FadeTransition(
//                     opacity: _fadeAnimation,
//                     child: Row(
//                       children: [
//                         Icon(Icons.person_add, color: AppColors.accentColor, size: 28),
//                         SizedBox(width: 12),
//                         Text(
//                           'Nouvel Adhérent',
//                           style: TextStyle(
//                             fontSize: 22,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.textColor,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                   SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _nomController,
//                     label: 'Nom *',
//                     icon: Icons.person,
//                     validator: (value) => value!.isEmpty ? 'Veuillez entrer un nom' : null,
//                   ),
//                   SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _prenomController,
//                     label: 'Prénom *',
//                     icon: Icons.person_outline,
//                     validator: (value) => value!.isEmpty ? 'Veuillez entrer un prénom' : null,
//                   ),
//                   SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _matriculeController,
//                     label: 'Matricule',
//                     icon: Icons.badge,
//                     enabled: false,
//                   ),
//                   SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _telephoneController,
//                     label: 'Téléphone',
//                     icon: Icons.phone,
//                     keyboardType: TextInputType.phone,
//                   ),
//                   SizedBox(height: 16),
//                   _buildTextField(
//                     controller: _emailController,
//                     label: 'Email *',
//                     icon: Icons.email,
//                     keyboardType: TextInputType.emailAddress,
//                     validator: (value) {
//                       if (value!.isEmpty) return 'Veuillez entrer un email';
//                       if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
//                         return 'Veuillez entrer un email valide';
//                       }
//                       return null;
//                     },
//                   ),
//                   SizedBox(height: 24),
//                   Center(
//                     child: AnimatedContainer(
//                       duration: Duration(milliseconds: 200),
//                       decoration: BoxDecoration(
//                         gradient: AppColors.accentGradient,
//                         borderRadius: BorderRadius.circular(12),
//                         boxShadow: [
//                           BoxShadow(
//                             color: AppColors.accentColor.withOpacity(_isLoading ? 0.3 : 0.6),
//                             blurRadius: 12,
//                             offset: Offset(0, 4),
//                           ),
//                         ],
//                       ),
//                       child: Material(
//                         color: Colors.transparent,
//                         child: InkWell(
//                           borderRadius: BorderRadius.circular(12),
//                           onTap: _isLoading ? null : _submitForm,
//                           splashColor: AppColors.white.withOpacity(0.3),
//                           child: Padding(
//                             padding: EdgeInsets.symmetric(vertical: 14, horizontal: 32),
//                             child: _isLoading
//                                 ? SizedBox(
//                                     width: 24,
//                                     height: 24,
//                                     child: CircularProgressIndicator(
//                                       color: AppColors.white,
//                                       strokeWidth: 2.5,
//                                     ),
//                                   )
//                                 : Row(
//                                     mainAxisSize: MainAxisSize.min,
//                                     children: [
//                                       Icon(Icons.save, color: AppColors.white, size: 20),
//                                       SizedBox(width: 8),
//                                       Text(
//                                         'Enregistrer (Ctrl+Alt+A)',
//                                         style: TextStyle(
//                                           fontSize: 16,
//                                           fontWeight: FontWeight.bold,
//                                           color: AppColors.white,
//                                         ),
//                                       ),
//                                     ],
//                                   ),
//                           ),
//                         ),
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildTextField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     String? Function(String?)? validator,
//     TextInputType? keyboardType,
//     bool enabled = true,
//   }) {
//     return FadeTransition(
//       opacity: _fadeAnimation,
//       child: AnimatedContainer(
//         duration: Duration(milliseconds: 300),
//         decoration: BoxDecoration(
//           borderRadius: BorderRadius.circular(12),
//           color: AppColors.lightBackgroundColor,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.2),
//               blurRadius: 8,
//               offset: Offset(0, 2),
//             ),
//           ],
//         ),
//         child: TextFormField(
//           controller: controller,
//           decoration: InputDecoration(
//             labelText: label,
//             labelStyle: TextStyle(color: AppColors.secondaryTextColor),
//             prefixIcon: Icon(icon, color: AppColors.accentColor),
//             border: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             enabledBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide.none,
//             ),
//             focusedBorder: OutlineInputBorder(
//               borderRadius: BorderRadius.circular(12),
//               borderSide: BorderSide(color: AppColors.accentColor, width: 2),
//             ),
//             contentPadding: EdgeInsets.symmetric(vertical: 16, horizontal: 12),
//           ),
//           validator: validator,
//           keyboardType: keyboardType,
//           style: TextStyle(color: AppColors.textColor),
//           enabled: enabled && !_isLoading,
//         ),
//       ),
//     );
//   }
// }


// import 'package:aqa_app/Adherent_Profile_Page.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/database_service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';

// class AddAdherentPage extends StatefulWidget {
//   const AddAdherentPage({Key? key}) : super(key: key);

//   @override
//   _AddAdherentPageState createState() => _AddAdherentPageState();
// }

// class _AddAdherentPageState extends State<AddAdherentPage> 
//     with TickerProviderStateMixin {
//   final _formKey = GlobalKey<FormState>();
//   final _nomController = TextEditingController();
//   final _prenomController = TextEditingController();
//   final _matriculeController = TextEditingController();
//   final _telephoneController = TextEditingController();
//   final _emailController = TextEditingController();
//   final FocusNode _focusNode = FocusNode();

//   bool _isLoading = false;
//   late AnimationController _animationController;
//   late AnimationController _buttonController;
//   late Animation<double> _fadeAnimation;
//   late Animation<double> _slideAnimation;
//   late Animation<double> _scaleAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _setupAnimations();
//     _generateMatricule();
//   }

//   void _setupAnimations() {
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 800),
//     );
    
//     _buttonController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 150),
//     );

//     _fadeAnimation = CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeOutCubic,
//     );

//     _slideAnimation = Tween<double>(
//       begin: 50.0,
//       end: 0.0,
//     ).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.easeOutCubic,
//     ));

//     _scaleAnimation = Tween<double>(
//       begin: 0.95,
//       end: 1.0,
//     ).animate(CurvedAnimation(
//       parent: _buttonController,
//       curve: Curves.easeOutBack,
//     ));

//     _animationController.forward();
//     _buttonController.forward();
//   }

//   @override
//   void dispose() {
//     _nomController.dispose();
//     _prenomController.dispose();
//     _matriculeController.dispose();
//     _telephoneController.dispose();
//     _emailController.dispose();
//     _focusNode.dispose();
//     _animationController.dispose();
//     _buttonController.dispose();
//     super.dispose();
//   }

//   Future<void> _generateMatricule() async {
//     try {
//       final dbService = DbService();
//       final count = await dbService.getAdherentsCount();
//       final newMatriculeNumber = count + 1;
//       _matriculeController.text = 'A${newMatriculeNumber.toString().padLeft(4, '0')}';
//     } catch (e) {
//       _matriculeController.text = 'A0001';
//       if (mounted) {
//         _showSnackBar(
//           'Erreur lors de la génération du matricule : $e',
//           AppColors.errorColor,
//           Icons.error_outline,
//         );
//       }
//     }
//   }

//   void _showSnackBar(String message, Color color, IconData icon) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Row(
//           children: [
//             Icon(icon, color: AppColors.white, size: 20),
//             SizedBox(width: 12),
//             Expanded(
//               child: Text(
//                 message,
//                 style: TextStyle(
//                   color: AppColors.white,
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//             ),
//           ],
//         ),
//         backgroundColor: color,
//         behavior: SnackBarBehavior.floating,
//         shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//         margin: EdgeInsets.all(16),
//         elevation: 6,
//         duration: const Duration(seconds: 4),
//       ),
//     );
//   }

//   Future<void> _submitForm() async {
//     if (!_formKey.currentState!.validate()) {
//       HapticFeedback.heavyImpact();
//       return;
//     }

//     setState(() => _isLoading = true);
//     HapticFeedback.mediumImpact();

//     _showSnackBar(
//       'Création de l\'adhérent en cours...',
//       AppColors.accentColor,
//       Icons.hourglass_empty,
//     );

//     try {
//       const password = "aqa123";
//       final dbService = DbService();
//       final adherentId = await dbService.createAdherentAccount(
//         email: _emailController.text.trim(),
//         password: password,
//         nom: _nomController.text.trim(),
//         prenom: _prenomController.text.trim(),
//         matricule: _matriculeController.text.trim(),
//         telephone: _telephoneController.text.trim().isEmpty 
//             ? null 
//             : _telephoneController.text.trim(),
//         createDefaultSubscription: true,
//       );

//       ScaffoldMessenger.of(context).hideCurrentSnackBar();
//       HapticFeedback.lightImpact();

//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Column(
//             mainAxisSize: MainAxisSize.min,
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Icon(Icons.check_circle, color: AppColors.white, size: 24),
//                   SizedBox(width: 12),
//                   Expanded(
//                     child: Text(
//                       'Adhérent créé avec succès !',
//                       style: TextStyle(
//                         color: AppColors.white,
//                         fontSize: 16,
//                         fontWeight: FontWeight.bold,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 12),
//               Container(
//                 padding: EdgeInsets.all(12),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.15),
//                   borderRadius: BorderRadius.circular(8),
//                 ),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       '📧 Email: ${_emailController.text.trim()}',
//                       style: TextStyle(color: AppColors.white, fontSize: 14),
//                     ),
//                     SizedBox(height: 4),
//                     Text(
//                       '🔐 Mot de passe: $password',
//                       style: TextStyle(color: AppColors.white, fontSize: 14),
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           backgroundColor: AppColors.successColor,
//           behavior: SnackBarBehavior.floating,
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           margin: EdgeInsets.all(16),
//           duration: const Duration(seconds: 6),
//         ),
//       );

//       await Future.delayed(Duration(milliseconds: 500));

//       final adherent = await dbService.getAdherentById(adherentId);
//       if (adherent != null && mounted) {
//         Navigator.pushReplacement(
//           context,
//           PageRouteBuilder(
//             pageBuilder: (context, animation, secondaryAnimation) =>
//                 AdherentProfilePage(adherentId: adherentId, adherent: adherent),
//             transitionsBuilder: (context, animation, secondaryAnimation, child) {
//               return SlideTransition(
//                 position: animation.drive(
//                   Tween(begin: Offset(1.0, 0.0), end: Offset.zero)
//                       .chain(CurveTween(curve: Curves.easeOutCubic)),
//                 ),
//                 child: child,
//               );
//             },
//             transitionDuration: Duration(milliseconds: 400),
//           ),
//         );
//       } else if (mounted) {
//         Navigator.pop(context, true);
//       }
//     } catch (e) {
//       ScaffoldMessenger.of(context).hideCurrentSnackBar();
//       HapticFeedback.heavyImpact();
//       _showSnackBar(
//         'Erreur lors de la création: $e',
//         AppColors.errorColor,
//         Icons.error,
//       );
//     } finally {
//       if (mounted) {
//         setState(() => _isLoading = false);
//       }
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenSize = MediaQuery.of(context).size;
//     final isTablet = screenSize.width > 600;
//     final padding = isTablet ? 32.0 : 20.0;

//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: _buildAppBar(isTablet),
//       body: RawKeyboardListener(
//         focusNode: _focusNode,
//         autofocus: true,
//         onKey: _handleKeyPress,
//         child: SafeArea(
//           child: LayoutBuilder(
//             builder: (context, constraints) {
//               return SingleChildScrollView(
//                 physics: BouncingScrollPhysics(),
//                 padding: EdgeInsets.all(padding),
//                 child: ConstrainedBox(
//                   constraints: BoxConstraints(
//                     maxWidth: isTablet ? 600 : double.infinity,
//                     minHeight: constraints.maxHeight - (padding * 2),
//                   ),
//                   child: _buildForm(isTablet),
//                 ),
//               );
//             },
//           ),
//         ),
//       ),
//     );
//   }

//   PreferredSizeWidget _buildAppBar(bool isTablet) {
//     return PreferredSize(
//       preferredSize: Size.fromHeight(70),
//       child: Container(
//         decoration: BoxDecoration(
//           gradient: AppColors.primaryGradient,
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.shadowColor.withOpacity(0.1),
//               blurRadius: 10,
//               offset: Offset(0, 2),
//             ),
//           ],
//         ),
//         child: AppBar(
//           backgroundColor: Colors.transparent,
//           elevation: 0,
//           centerTitle: true,
//           leading: Container(
//             margin: EdgeInsets.all(12),
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.15),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: IconButton(
//               icon: Icon(Icons.arrow_back_ios_rounded, 
//                 color: AppColors.white, size: 18),
//               onPressed: () {
//                 HapticFeedback.lightImpact();
//                 Navigator.pop(context);
//               },
//             ),
//           ),
//           title: Text(
//             'Nouvel Adhérent',
//             style: TextStyle(
//               fontSize: isTablet ? 24 : 22,
//               fontWeight: FontWeight.bold,
//               color: AppColors.white,
//               letterSpacing: 0.5,
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   void _handleKeyPress(RawKeyEvent event) {
//     if (_isLoading) return;
//     if (event is RawKeyDownEvent &&
//         event.isControlPressed &&
//         event.isAltPressed &&
//         event.logicalKey == LogicalKeyboardKey.keyA) {
//       _submitForm();
//     }
//   }

//   Widget _buildForm(bool isTablet) {
//     return Form(
//       key: _formKey,
//       child: Column(
//         children: [
//           _buildHeader(isTablet),
//           SizedBox(height: isTablet ? 32 : 24),
//           ..._buildFormFields(isTablet),
//           SizedBox(height: isTablet ? 40 : 32),
//           _buildSubmitButton(isTablet),
//           SizedBox(height: 16),
//           _buildKeyboardHint(isTablet),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader(bool isTablet) {
//     return AnimatedBuilder(
//       animation: _slideAnimation,
//       builder: (context, child) {
//         return Transform.translate(
//           offset: Offset(0, _slideAnimation.value),
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: Container(
//               width: double.infinity,
//               padding: EdgeInsets.all(isTablet ? 28 : 24),
//               decoration: BoxDecoration(
//                 color: AppColors.lightBackgroundColor,
//                 borderRadius: BorderRadius.circular(20),
//                 boxShadow: [
//                   BoxShadow(
//                     color: AppColors.shadowColor.withOpacity(0.08),
//                     blurRadius: 20,
//                     offset: Offset(0, 4),
//                   ),
//                 ],
//               ),
//               child: Row(
//                 children: [
//                   Container(
//                     padding: EdgeInsets.all(16),
//                     decoration: BoxDecoration(
//                       color: AppColors.accentColor.withOpacity(0.1),
//                       borderRadius: BorderRadius.circular(16),
//                       border: Border.all(
//                         color: AppColors.accentColor.withOpacity(0.2),
//                         width: 1,
//                       ),
//                     ),
//                     child: Icon(
//                       Icons.person_add_alt_1_rounded,
//                       color: AppColors.accentColor,
//                       size: isTablet ? 32 : 28,
//                     ),
//                   ),
//                   SizedBox(width: 16),
//                   Expanded(
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         Text(
//                           'Nouveau membre',
//                           style: TextStyle(
//                             fontSize: isTablet ? 22 : 20,
//                             fontWeight: FontWeight.bold,
//                             color: AppColors.textColor,
//                           ),
//                         ),
//                         SizedBox(height: 4),
//                         Text(
//                           'Complétez les informations ci-dessous',
//                           style: TextStyle(
//                             fontSize: isTablet ? 16 : 14,
//                             color: AppColors.secondaryTextColor,
//                             fontWeight: FontWeight.w500,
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

//   List<Widget> _buildFormFields(bool isTablet) {
//     final fields = [
//       {'controller': _nomController, 'label': 'Nom', 'icon': Icons.person_rounded, 'required': true},
//       {'controller': _prenomController, 'label': 'Prénom', 'icon': Icons.person_outline_rounded, 'required': true},
//       {'controller': _matriculeController, 'label': 'Matricule', 'icon': Icons.badge_rounded, 'required': true},
//       {'controller': _telephoneController, 'label': 'Téléphone', 'icon': Icons.phone_rounded, 'required': false, 'type': TextInputType.phone},
//       {'controller': _emailController, 'label': 'Email', 'icon': Icons.email_rounded, 'required': true, 'type': TextInputType.emailAddress},
//     ];

//     return fields.asMap().entries.map((entry) {
//       final index = entry.key;
//       final field = entry.value;
      
//       return Padding(
//         padding: EdgeInsets.only(bottom: isTablet ? 24 : 20),
//         child: _buildAnimatedTextField(
//           controller: field['controller'] as TextEditingController,
//           label: field['label'] as String,
//           icon: field['icon'] as IconData,
//           isRequired: field['required'] as bool,
//           keyboardType: field['type'] as TextInputType?,
//           isTablet: isTablet,
//           delay: index * 100,
//         ),
//       );
//     }).toList();
//   }

//   Widget _buildAnimatedTextField({
//     required TextEditingController controller,
//     required String label,
//     required IconData icon,
//     required bool isRequired,
//     TextInputType? keyboardType,
//     required bool isTablet,
//     required int delay,
//   }) {
//     return FutureBuilder(
//       future: Future.delayed(Duration(milliseconds: delay)),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState != ConnectionState.done) {
//           return Container(
//             height: isTablet ? 70 : 65,
//             decoration: BoxDecoration(
//               color: AppColors.lightBackgroundColor.withOpacity(0.3),
//               borderRadius: BorderRadius.circular(16),
//             ),
//           );
//         }

//         return FadeTransition(
//           opacity: _fadeAnimation,
//           child: Container(
//             decoration: BoxDecoration(
//               color: AppColors.lightBackgroundColor,
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.shadowColor.withOpacity(0.04),
//                   blurRadius: 12,
//                   offset: Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: TextFormField(
//               controller: controller,
//               keyboardType: keyboardType,
//               enabled: !_isLoading,
//               style: TextStyle(
//                 color: AppColors.textColor,
//                 fontSize: isTablet ? 16 : 15,
//                 fontWeight: FontWeight.w500,
//               ),
//               decoration: InputDecoration(
//                 labelText: isRequired ? '$label *' : label,
//                 labelStyle: TextStyle(
//                   color: AppColors.secondaryTextColor,
//                   fontSize: isTablet ? 16 : 14,
//                   fontWeight: FontWeight.w500,
//                 ),
//                 prefixIcon: Container(
//                   margin: EdgeInsets.all(12),
//                   padding: EdgeInsets.all(8),
//                   decoration: BoxDecoration(
//                     color: AppColors.accentColor.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                   child: Icon(icon, color: AppColors.accentColor, size: isTablet ? 22 : 20),
//                 ),
//                 border: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide.none,
//                 ),
//                 focusedBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(color: AppColors.accentColor, width: 2),
//                 ),
//                 errorBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(color: AppColors.errorColor, width: 2),
//                 ),
//                 focusedErrorBorder: OutlineInputBorder(
//                   borderRadius: BorderRadius.circular(16),
//                   borderSide: BorderSide(color: AppColors.errorColor, width: 2),
//                 ),
//                 filled: true,
//                 fillColor: AppColors.lightBackgroundColor,
//                 contentPadding: EdgeInsets.symmetric(
//                   vertical: isTablet ? 22 : 18,
//                   horizontal: 16,
//                 ),
//               ),
//               validator: (value) {
//                 if (!isRequired) return null;
//                 if (value == null || value.isEmpty) {
//                   return 'Ce champ est requis';
//                 }
//                 if (label == 'Email' && !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
//                   return 'Email invalide';
//                 }
//                 return null;
//               },
//               onTap: () => HapticFeedback.selectionClick(),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildSubmitButton(bool isTablet) {
//     return ScaleTransition(
//       scale: _scaleAnimation,
//       child: Container(
//         width: double.infinity,
//         constraints: BoxConstraints(maxWidth: isTablet ? 400 : double.infinity),
//         height: isTablet ? 60 : 55,
//         decoration: BoxDecoration(
//           color: AppColors.accentColor,
//           borderRadius: BorderRadius.circular(16),
//           boxShadow: [
//             BoxShadow(
//               color: AppColors.accentColor.withOpacity(0.3),
//               blurRadius: 20,
//               offset: Offset(0, 8),
//             ),
//           ],
//         ),
//         child: Material(
//           color: Colors.transparent,
//           child: InkWell(
//             borderRadius: BorderRadius.circular(16),
//             onTap: _isLoading ? null : () {
//               HapticFeedback.mediumImpact();
//               _submitForm();
//             },
//             child: Center(
//               child: AnimatedSwitcher(
//                 duration: Duration(milliseconds: 300),
//                 child: _isLoading
//                     ? SizedBox(
//                         key: ValueKey('loading'),
//                         width: 24,
//                         height: 24,
//                         child: CircularProgressIndicator(
//                           color: AppColors.white,
//                           strokeWidth: 2.5,
//                         ),
//                       )
//                     : Row(
//                         key: ValueKey('save'),
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Icon(Icons.save_rounded, 
//                             color: AppColors.white, size: isTablet ? 24 : 22),
//                           SizedBox(width: 12),
//                           Text(
//                             'Créer l\'adhérent',
//                             style: TextStyle(
//                               fontSize: isTablet ? 18 : 16,
//                               fontWeight: FontWeight.bold,
//                               color: AppColors.white,
//                               letterSpacing: 0.3,
//                             ),
//                           ),
//                         ],
//                       ),
//               ),
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildKeyboardHint(bool isTablet) {
//     if (isTablet) return SizedBox.shrink();

//     return FadeTransition(
//       opacity: _fadeAnimation,
//       // child: Container(
//       //   padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       //   decoration: BoxDecoration(
//       //     color: AppColors.accentColor.withOpacity(0.08),
//       //     borderRadius: BorderRadius.circular(20),
//       //     border: Border.all(
//       //       color: AppColors.accentColor.withOpacity(0.2),
//       //       width: 1,
//       //     ),
//       //   ),
//       //   // child: Row(
//       //   //   mainAxisSize: MainAxisSize.min,
//       //   //   children: [
//       //   //     Icon(Icons.keyboard_rounded, 
//       //   //       color: AppColors.accentColor, size: 16),
//       //   //     SizedBox(width: 8),
//       //   //     Text(
//       //   //       'Raccourci: Ctrl + Alt + A',
//       //   //       style: TextStyle(
//       //   //         fontSize: 12,
//       //   //         color: AppColors.accentColor,
//       //   //         fontWeight: FontWeight.w600,
//       //   //       ),
//       //   //     ),
//       //   //   ],
//       //   // ),
//       // ),
//     );
//   }
// }






import 'package:aqa_app/Adherent_Profile_Page.dart';
import 'package:aqa_app/App_Colors.dart';
import 'package:aqa_app/database_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class AddAdherentPage extends StatefulWidget {
  const AddAdherentPage({Key? key}) : super(key: key);

  @override
  _AddAdherentPageState createState() => _AddAdherentPageState();
}

class _AddAdherentPageState extends State<AddAdherentPage> 
    with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _prenomController = TextEditingController();
  final _matriculeController = TextEditingController();
  final _telephoneController = TextEditingController();
  final _emailController = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool _isLoading = false;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _generateMatricule();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _animationController.forward();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _matriculeController.dispose();
    _telephoneController.dispose();
    _emailController.dispose();
    _focusNode.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _generateMatricule() async {
    try {
      final dbService = DbService();
      final count = await dbService.getAdherentsCount();
      final newMatriculeNumber = count + 1;
      _matriculeController.text = 'A${newMatriculeNumber.toString().padLeft(4, '0')}';
    } catch (e) {
      _matriculeController.text = 'A0001';
      if (mounted) {
        _showErrorSnackBar('Erreur lors de la génération du matricule : $e');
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

  void _showSuccessSnackBar(String message, String email, String password) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.white, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    message,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.15),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Email: $email',
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Mot de passe: $password',
                    style: GoogleFonts.poppins(color: Colors.white, fontSize: 14),
                  ),
                ],
              ),
            ),
          ],
        ),
        backgroundColor: Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 6),
      ),
    );
  }



Future<void> _submitForm() async {
  if (!_formKey.currentState!.validate()) {
    HapticFeedback.heavyImpact();
    return;
  }

  setState(() => _isLoading = true);
  HapticFeedback.mediumImpact();

  try {
    const password = "aqa123";
    final dbService = DbService();
    
    // Transformation du nom en majuscules et du prénom avec première lettre en majuscule
    String formattedNom = _nomController.text.trim().toUpperCase();
    String formattedPrenom = _prenomController.text.trim().isNotEmpty
        ? _prenomController.text.trim()[0].toUpperCase() +
          _prenomController.text.trim().substring(1).toLowerCase()
        : '';

    final adherentId = await dbService.createAdherentAccount(
      email: _emailController.text.trim(),
      password: password,
      nom: formattedNom, // Nom en majuscules
      prenom: formattedPrenom, // Première lettre en majuscule
      matricule: _matriculeController.text.trim(),
      telephone: _telephoneController.text.trim().isEmpty 
          ? null 
          : _telephoneController.text.trim(),
      createDefaultSubscription: true,
    );

    HapticFeedback.lightImpact();
    _showSuccessSnackBar(
      'Adhérent créé avec succès !',
      _emailController.text.trim(),
      password,
    );

    await Future.delayed(const Duration(milliseconds: 500));

    final adherent = await dbService.getAdherentById(adherentId);
    if (adherent != null && mounted) {
      Navigator.pushReplacement(
        context,
        PageRouteBuilder(
          pageBuilder: (context, animation, secondaryAnimation) =>
              AdherentProfilePage(adherentId: adherentId, adherent: adherent),
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return SlideTransition(
              position: animation.drive(
                Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
                    .chain(CurveTween(curve: Curves.easeOutCubic)),
              ),
              child: child,
            );
          },
          transitionDuration: const Duration(milliseconds: 400),
        ),
      );
    } else if (mounted) {
      Navigator.pop(context, true);
    }
  } catch (e) {
    HapticFeedback.heavyImpact();
    _showErrorSnackBar('Erreur lors de la création: $e');
  } finally {
    if (mounted) {
      setState(() => _isLoading = false);
    }
  }
}


  // Future<void> _submitForm() async {
  //   if (!_formKey.currentState!.validate()) {
  //     HapticFeedback.heavyImpact();
  //     return;
  //   }

  //   setState(() => _isLoading = true);
  //   HapticFeedback.mediumImpact();

  //   try {
  //     const password = "aqa123";
  //     final dbService = DbService();
  //     final adherentId = await dbService.createAdherentAccount(
  //       email: _emailController.text.trim(),
  //       password: password,
  //       nom: _nomController.text.trim(),
  //       prenom: _prenomController.text.trim(),
  //       matricule: _matriculeController.text.trim(),
  //       telephone: _telephoneController.text.trim().isEmpty 
  //           ? null 
  //           : _telephoneController.text.trim(),
  //       createDefaultSubscription: true,
  //     );

  //     HapticFeedback.lightImpact();
  //     _showSuccessSnackBar(
  //       'Adhérent créé avec succès !',
  //       _emailController.text.trim(),
  //       password,
  //     );

  //     await Future.delayed(const Duration(milliseconds: 500));

  //     final adherent = await dbService.getAdherentById(adherentId);
  //     if (adherent != null && mounted) {
  //       Navigator.pushReplacement(
  //         context,
  //         PageRouteBuilder(
  //           pageBuilder: (context, animation, secondaryAnimation) =>
  //               AdherentProfilePage(adherentId: adherentId, adherent: adherent),
  //           transitionsBuilder: (context, animation, secondaryAnimation, child) {
  //             return SlideTransition(
  //               position: animation.drive(
  //                 Tween(begin: const Offset(1.0, 0.0), end: Offset.zero)
  //                     .chain(CurveTween(curve: Curves.easeOutCubic)),
  //               ),
  //               child: child,
  //             );
  //           },
  //           transitionDuration: const Duration(milliseconds: 400),
  //         ),
  //       );
  //     } else if (mounted) {
  //       Navigator.pop(context, true);
  //     }
  //   } catch (e) {
  //     HapticFeedback.heavyImpact();
  //     _showErrorSnackBar('Erreur lors de la création: $e');
  //   } finally {
  //     if (mounted) {
  //       setState(() => _isLoading = false);
  //     }
  //   }
  // }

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
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required bool isRequired,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      enabled: !_isLoading,
      style: GoogleFonts.poppins(
        color: Colors.grey.shade800,
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        labelText: isRequired ? '$label *' : label,
        labelStyle: GoogleFonts.poppins(
          color: Colors.grey.shade600,
          fontSize: 14,
          fontWeight: FontWeight.w500,
        ),
        prefixIcon: Icon(
          icon,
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
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red.shade400, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: Colors.red.shade400, width: 2),
        ),
        filled: true,
        fillColor: Colors.grey.shade50,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      validator: (value) {
        if (!isRequired) return null;
        if (value == null || value.isEmpty) {
          return 'Ce champ est requis';
        }
        if (label == 'Email' && !RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
          return 'Email invalide';
        }
        return null;
      },
      onTap: () => HapticFeedback.selectionClick(),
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
          'Nouvel Adhérent',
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
          onPressed: () {
            HapticFeedback.lightImpact();
            Navigator.pop(context);
          },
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
                    'Création en cours...',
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
                        // En-tête
                        _buildCard(
                          child: Row(
                            children: [
                              CircleAvatar(
                                radius: 24,
                                backgroundColor: AppColors.accentColor.withOpacity(0.1),
                                child: Icon(
                                  Icons.person_add_alt_1,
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
                                      'Nouveau membre',
                                      style: GoogleFonts.poppins(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.grey.shade800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Complétez les informations ci-dessous',
                                      style: GoogleFonts.poppins(
                                        fontSize: 12,
                                        color: Colors.grey.shade600,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Informations personnelles
                        _buildCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Informations personnelles',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildTextField(
                                controller: _nomController,
                                label: 'Nom',
                                icon: Icons.person,
                                isRequired: true,
                              ),
                              const SizedBox(height: 16),
                              _buildTextField(
                                controller: _prenomController,
                                label: 'Prénom',
                                icon: Icons.person_outline,
                                isRequired: true,
                              ),
                              const SizedBox(height: 16),
                              _buildTextField(
                                controller: _matriculeController,
                                label: 'Matricule',
                                icon: Icons.badge,
                                isRequired: true,
                              ),
                            ],
                          ),
                        ),

                        // Informations de contact
                        _buildCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Informations de contact',
                                style: GoogleFonts.poppins(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.grey.shade800,
                                ),
                              ),
                              const SizedBox(height: 16),
                              _buildTextField(
                                controller: _telephoneController,
                                label: 'Téléphone',
                                icon: Icons.phone,
                                isRequired: false,
                                keyboardType: TextInputType.phone,
                              ),
                              const SizedBox(height: 16),
                              _buildTextField(
                                controller: _emailController,
                                label: 'Email',
                                icon: Icons.email,
                                isRequired: true,
                                keyboardType: TextInputType.emailAddress,
                              ),
                            ],
                          ),
                        ),

                        // Information sur le mot de passe
                        Container(
                          margin: const EdgeInsets.only(bottom: 16),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: Colors.blue.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.blue.shade200),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: Colors.blue.shade600,
                                size: 20,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Le mot de passe par défaut sera : aqa123',
                                  style: GoogleFonts.poppins(
                                    fontSize: 12,
                                    color: Colors.blue.shade700,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Bouton de création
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
                              onTap: _isLoading ? null : () {
                                HapticFeedback.mediumImpact();
                                _submitForm();
                              },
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
                                    : Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          const Icon(
                                            Icons.person_add,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 12),
                                          Text(
                                            'Créer l\'adhérent',
                                            style: GoogleFonts.poppins(
                                              fontSize: 16,
                                              color: Colors.white,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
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