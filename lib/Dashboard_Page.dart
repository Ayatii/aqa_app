// import 'package:aqa_app/Adherents_management.dart';
// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Coachs_Management.dart';
// import 'package:aqa_app/Group_Management.dart';
// import 'package:aqa_app/Manage_Phases_Page.dart';
// import 'package:aqa_app/Piscines_Management.dart';
// import 'package:aqa_app/Ranking_Page.dart';
// import 'package:aqa_app/Store_Page.dart';
// import 'package:flutter/material.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class DashboardPage extends StatefulWidget {
//   const DashboardPage({super.key});

//   @override
//   State<DashboardPage> createState() => _DashboardPageState();
// }

// class _DashboardPageState extends State<DashboardPage> 
//     with SingleTickerProviderStateMixin {
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late Animation<Offset> _slideAnimation;

//   @override
//   void initState() {
//     super.initState();
//     _animationController = AnimationController(
//       vsync: this,
//       duration: const Duration(milliseconds: 800),
//     );
    
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );
    
//     _slideAnimation = Tween<Offset>(
//       begin: const Offset(0, 0.3),
//       end: Offset.zero,
//     ).animate(CurvedAnimation(
//       parent: _animationController,
//       curve: Curves.elasticOut,
//     ));
    
//     _animationController.forward();
//   }

//   @override
//   void dispose() {
//     if (_animationController.isAnimating) {
//       _animationController.stop();
//     }
//     _animationController.dispose();
//     super.dispose();
//   }

//   void _navigateToPage(Widget page) {
//     Navigator.push(
//       context,
//       MaterialPageRoute(builder: (context) => page),
//     );
//   }
//   void _showHelpDialog() {
//     showDialog(
//       context: context,
//       builder: (context) {
//         final isMobile = MediaQuery.of(context).size.width < 600;
//         return Dialog(
//           backgroundColor: Colors.white.withOpacity(0.95),
//           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
//           elevation: 3,
//           child: FadeTransition(
//             opacity: _fadeAnimation,
//             child: ScaleTransition(
//               scale: Tween<double>(begin: 0.95, end: 1.0).animate(CurvedAnimation(
//                 parent: _animationController,
//                 curve: Curves.easeOut,
//               )),
//               child: Padding(
//                 padding: EdgeInsets.all(isMobile ? 16 : 24),
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Row(
//                       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                       children: [
//                         Text(
//                           'Aide',
//                           style: GoogleFonts.poppins(
//                             fontSize: 14,
//                             fontWeight: FontWeight.w600,
//                             color: AppColors.textColor,
//                           ),
//                         ),
//                         IconButton(
//                           icon: Icon(Icons.close, color: AppColors.secondaryTextColor, size: 20),
//                           onPressed: () => Navigator.pop(context),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 12),
//                     Text(
//                       'AQA Sports App',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                         color: AppColors.textColor,
//                       ),
//                     ),
//                     Text(
//                       'Version 1.2, September 2025',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         color: AppColors.secondaryTextColor,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'Website: aqasports.pro',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         color: AppColors.accentColor,
//                         decoration: TextDecoration.underline,
//                       ),
//                     ),
//                     const SizedBox(height: 8),
//                     Text(
//                       'L’application est en cours de mise à jour',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         color: AppColors.secondaryTextColor,
//                         fontStyle: FontStyle.italic,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Align(
//                       alignment: Alignment.centerRight,
//                       child: ElevatedButton(
//                         onPressed: () => Navigator.pop(context),
//                         style: ElevatedButton.styleFrom(
//                           backgroundColor: AppColors.accentColor,
//                           shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//                           padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                         ),
//                         child: Text(
//                           'Fermer',
//                           style: GoogleFonts.poppins(
//                             fontSize: 12,
//                             color: Colors.white,
//                             fontWeight: FontWeight.w600,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final screenHeight = MediaQuery.of(context).size.height;
//     final isMobile = screenWidth < 600;
//     final isTablet = screenWidth >= 600 && screenWidth < 1024;
    
//     // Calcul dynamique du nombre de colonnes
//     int crossAxisCount;
//     if (screenWidth < 400) {
//       crossAxisCount = 2; // Mobile très petit - 2 colonnes
//     } else if (screenWidth < 600) {
//       crossAxisCount = 3; // Mobile - 3 colonnes
//     } else if (screenWidth < 900) {
//       crossAxisCount = 4; // Tablet portrait - 4 colonnes
//     } else {
//       crossAxisCount = 5; // Desktop/Tablet landscape - 5 colonnes
//     }

//     return Scaffold(
//       body: CustomScrollView(
//         slivers: [
//           // AppBar personnalisé avec effet de parallaxe
//           SliverAppBar(
//             expandedHeight: screenHeight * 0.25,
//             floating: false,
//             pinned: true,
//             elevation: 0,
//             backgroundColor: AppColors.primaryColor,
//             flexibleSpace: FlexibleSpaceBar(
//               background: Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       AppColors.primaryColor,
//                       AppColors.primaryColor.withOpacity(0.8),
//                       AppColors.accentColor.withOpacity(0.6),
//                     ],
//                   ),
//                 ),
//                 child: SafeArea(
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 20),
//                     child: Column(
//                       mainAxisAlignment: MainAxisAlignment.center,
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         const SizedBox(height: 40),
//                         FadeTransition(
//                           opacity: _fadeAnimation,
//                           child: Row(
//                             children: [
//                               Container(
//                                 padding: const EdgeInsets.all(12),
//                                 decoration: BoxDecoration(
//                                   color: Colors.white.withOpacity(0.2),
//                                   borderRadius: BorderRadius.circular(16),
//                                 ),
//                                 child: Image.asset(
//                                   'assets/a.png',
//                                   width: isMobile ? 32 : 40,
//                                   height: isMobile ? 32 : 40,
//                                 ),
//                               ),
//                               const SizedBox(width: 16),
//                               Expanded(
//                                 child: Column(
//                                   crossAxisAlignment: CrossAxisAlignment.start,
//                                   children: [
//                                     Text(
//                                       'AQA Sports',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: isMobile ? 24 : 32,
//                                         fontWeight: FontWeight.bold,
//                                         color: AppColors.white,
//                                       ),
//                                     ),
//                                     Text(
//                                       'Tableau de Bord',
//                                       style: GoogleFonts.poppins(
//                                         fontSize: isMobile ? 14 : 16,
//                                         color: AppColors.white.withOpacity(0.8),
//                                         fontWeight: FontWeight.w400,
//                                       ),
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//             leading: Builder(
//               builder: (context) => Container(
//                 margin: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: IconButton(
//                   icon: Icon(Icons.menu, color: AppColors.white),
//                   onPressed: () => Scaffold.of(context).openDrawer(),
//                 ),
//               ),
//             ),
//             actions: [
//               Container(
//                 margin: const EdgeInsets.all(8),
//                 decoration: BoxDecoration(
//                   color: Colors.white.withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: IconButton(
//                   icon: Icon(Icons.notifications_outlined, color: AppColors.white),
//                   onPressed: () {},
//                 ),
//               ),
//             ],
//           ),
          
//           // Contenu principal
//           SliverPadding(
//             padding: EdgeInsets.symmetric(
//               horizontal: screenWidth * 0.05,
//               vertical: 20,
//             ),
//             sliver: SliverToBoxAdapter(
//               child: Padding(
//                 padding: const EdgeInsets.only(bottom: 8),
//                 child: FadeTransition(
//                   opacity: _fadeAnimation,
//                   child: SlideTransition(
//                     position: _slideAnimation,
//                     child: Column(
//                       crossAxisAlignment: CrossAxisAlignment.start,
//                       children: [
//                         // Section de bienvenue
//                         Container(
//                           width: double.infinity,
//                           padding: const EdgeInsets.all(20),
//                           margin: const EdgeInsets.only(bottom: 24),
//                           decoration: BoxDecoration(
//                             gradient: LinearGradient(
//                               colors: [
//                                 AppColors.white,
//                                 AppColors.white.withOpacity(0.9),
//                               ],
//                             ),
//                             borderRadius: BorderRadius.circular(20),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.black.withOpacity(0.05),
//                                 blurRadius: 20,
//                                 offset: const Offset(0, 10),
//                               ),
//                             ],
//                           ),
//                           child: Column(
//                             crossAxisAlignment: CrossAxisAlignment.start,
//                             children: [
//                               Text(
//                                 'Bienvenue',
//                                 style: GoogleFonts.poppins(
//                                   fontSize: isMobile ? 20 : 24,
//                                   fontWeight: FontWeight.w600,
//                                   color: AppColors.textColor,
//                                 ),
//                               ),
//                               const SizedBox(height: 8),
//                               Text(
//                                 'Gérez votre centre aquatique facilement وفقكم الله ',
//                                 style: GoogleFonts.poppins(
//                                   fontSize: isMobile ? 14 : 16,
//                                   color: AppColors.textColor.withOpacity(0.7),
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ),
                        
//                         // Titre de la section
//                         Padding(
//                           padding: const EdgeInsets.only(bottom: 10),
//                           child: Text(
//                             'Actions Rapides',
//                             style: GoogleFonts.poppins(
//                               fontSize: isMobile ? 18 : 22,
//                               fontWeight: FontWeight.w600,
//                               color: AppColors.textColor,
//                             ),
//                           ),
//                         ),
                        
//                         // Grille d'actions avec cartes réduites
//                         GridView.builder(
//                           shrinkWrap: true,
//                           physics: const NeverScrollableScrollPhysics(),
//                           gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
//                             crossAxisCount: crossAxisCount,
//                             crossAxisSpacing: 12,
//                             mainAxisSpacing: 12,
//                             childAspectRatio: 1.0, // Cartes carrées compactes
//                           ),
//                           itemCount: _getActionItems().length,
//                           itemBuilder: (context, index) {
//                             final item = _getActionItems()[index];
//                             return _buildModernActionButton(
//                               item['title'],
//                               item['icon'],
//                               item['color'],
//                               item['gradient'],
//                               item['onPressed'],
//                               index,
//                             );
//                           },
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//       drawer: _buildModernDrawer(context, isMobile),
//     );
//   }

//   List<Map<String, dynamic>> _getActionItems() {
//     return [
//       {
//         'title': 'Adhérents',
//         'icon': Icons.people_rounded,
//         'color': AppColors.accentColor,
//         'gradient': [AppColors.accentColor, AppColors.accentColor.withOpacity(0.7)],
//         'onPressed': () => Navigator.push(
//           context,
//           PageRouteBuilder(
//             pageBuilder: (context, animation, secondaryAnimation) => AdherentsManagement(),
//             transitionsBuilder: (context, animation, secondaryAnimation, child) {
//               return SlideTransition(
//                 position: Tween<Offset>(
//                   begin: const Offset(1.0, 0.0),
//                   end: Offset.zero,
//                 ).animate(animation),
//                 child: child,
//               );
//             },
//           ),
//         ),
//       },
//       {
//         'title': 'Piscines',
//         'icon': Icons.pool_rounded,
//         'color': AppColors.successColor,
//         'gradient': [AppColors.successColor, AppColors.successColor.withOpacity(0.7)],
//         'onPressed': () => Navigator.push(
//           context,
//           PageRouteBuilder(
//             pageBuilder: (context, animation, secondaryAnimation) => const PiscineManagementPage(),
//             transitionsBuilder: (context, animation, secondaryAnimation, child) {
//               return SlideTransition(
//                 position: Tween<Offset>(
//                   begin: const Offset(1.0, 0.0),
//                   end: Offset.zero,
//                 ).animate(animation),
//                 child: child,
//               );
//             },
//           ),
//         ),
//       },
//       {
//         'title': 'Coachs',
//         'icon': Icons.person_rounded,
//         'color': const Color.fromARGB(255, 236, 29, 29),
//         'gradient': [const Color.fromARGB(255, 236, 29, 29), const Color.fromARGB(255, 200, 25, 25)],
//         'onPressed': () => Navigator.push(
//           context,
//           PageRouteBuilder(
//             pageBuilder: (context, animation, secondaryAnimation) => const CoachManagementPage(),
//             transitionsBuilder: (context, animation, secondaryAnimation, child) {
//               return SlideTransition(
//                 position: Tween<Offset>(
//                   begin: const Offset(1.0, 0.0),
//                   end: Offset.zero,
//                 ).animate(animation),
//                 child: child,
//               );
//             },
//           ),
//         ),
//       },
//       {
//         'title': 'Groupes',
//         'icon': Icons.groups_rounded,
//         'color': AppColors.alternativeAccent,
//         'gradient': [AppColors.alternativeAccent, AppColors.alternativeAccent.withOpacity(0.7)],
//         'onPressed': () => Navigator.push(
//           context,
//           PageRouteBuilder(
//             pageBuilder: (context, animation, secondaryAnimation) => const GroupManagementPage(),
//             transitionsBuilder: (context, animation, secondaryAnimation, child) {
//               return SlideTransition(
//                 position: Tween<Offset>(
//                   begin: const Offset(1.0, 0.0),
//                   end: Offset.zero,
//                 ).animate(animation),
//                 child: child,
//               );
//             },
//           ),
//         ),
//       },
//       {
//         'title': 'Chapitres',
//         'icon': Icons.book_rounded,
//         'color': AppColors.secondaryColor,
//         'gradient': [AppColors.secondaryColor, AppColors.secondaryColor.withOpacity(0.7)],
//         'onPressed': () => Navigator.push(
//           context,
//           PageRouteBuilder(
//             pageBuilder: (context, animation, secondaryAnimation) => const ManagePhasesPage(),
//             transitionsBuilder: (context, animation, secondaryAnimation, child) {
//               return SlideTransition(
//                 position: Tween<Offset>(
//                   begin: const Offset(1.0, 0.0),
//                   end: Offset.zero,
//                 ).animate(animation),
//                 child: child,
//               );
//             },
//           ),
//         ),
//       },
//       {
//         'title': 'Classement',
//         'icon': Icons.flag_rounded,
//         'color': const Color.fromARGB(255, 6, 166, 240),
//         'gradient': [const Color.fromARGB(255, 6, 166, 240), const Color.fromARGB(255, 4, 120, 180)],
//         'onPressed': () => Navigator.push(
//           context,
//           PageRouteBuilder(
//             pageBuilder: (context, animation, secondaryAnimation) => const RankingPage(),
//             transitionsBuilder: (context, animation, secondaryAnimation, child) {
//               return SlideTransition(
//                 position: Tween<Offset>(
//                   begin: const Offset(1.0, 0.0),
//                   end: Offset.zero,
//                 ).animate(animation),
//                 child: child,
//               );
//             },
//           ),
//         ),
//       },
//       {
//         'title': 'AQA Store',
//         'icon': Icons.store_rounded,
//         'color': const Color.fromARGB(255, 11, 104, 68),
//         'gradient': [const Color.fromARGB(255, 20, 190, 4), const Color.fromARGB(255, 4, 120, 180)],
//         'onPressed': () => Navigator.push(
//           context,
//           PageRouteBuilder(
//             pageBuilder: (context, animation, secondaryAnimation) => const StorePage(),
//             transitionsBuilder: (context, animation, secondaryAnimation, child) {
//               return SlideTransition(
//                 position: Tween<Offset>(
//                   begin: const Offset(1.0, 0.0),
//                   end: Offset.zero,
//                 ).animate(animation),
//                 child: child,
//               );
//             },
//           ),
//         ),
//       },
//     ];
//   }

//   Widget _buildModernActionButton(
//     String title,
//     IconData icon,
//     Color color,
//     List<Color> gradient,
//     VoidCallback? onPressed,
//     int index,
//   ) {
//     final screenWidth = MediaQuery.of(context).size.width;
//     final isMobile = screenWidth < 600;
    
//     return AnimatedContainer(
//       duration: Duration(milliseconds: 300 + (index * 100)),
//       child: Material(
//         elevation: 6,
//         borderRadius: BorderRadius.circular(16),
//         shadowColor: color.withOpacity(0.25),
//         child: InkWell(
//           borderRadius: BorderRadius.circular(16),
//           onTap: onPressed,
//           child: Container(
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: gradient,
//               ),
//               borderRadius: BorderRadius.circular(16),
//             ),
//             child: Stack(
//               children: [
//                 // Effet de brillance réduit
//                 Positioned(
//                   top: 8,
//                   right: 8,
//                   child: Container(
//                     width: 16,
//                     height: 16,
//                     decoration: BoxDecoration(
//                       color: Colors.white.withOpacity(0.2),
//                       borderRadius: BorderRadius.circular(8),
//                     ),
//                   ),
//                 ),
//                 // Contenu principal compact
//                 Padding(
//                   padding: const EdgeInsets.all(12),
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       Container(
//                         padding: const EdgeInsets.all(8),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(12),
//                         ),
//                         child: Icon(
//                           icon,
//                           size: isMobile ? 34 : 38,
//                           color: AppColors.white,
//                         ),
//                       ),
//                       const SizedBox(height: 8),
//                       Text(
//                         title,
//                         textAlign: TextAlign.center,
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                         style: GoogleFonts.poppins(
//                           fontSize: isMobile ? 12 : 14,
//                           fontWeight: FontWeight.w600,
//                           color: AppColors.white,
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

//   Widget _buildModernDrawer(BuildContext context, bool isMobile) {
//     return Drawer(
//       backgroundColor: AppColors.white,
//       shape: const RoundedRectangleBorder(
//         borderRadius: BorderRadius.only(
//           topRight: Radius.circular(20),
//           bottomRight: Radius.circular(20),
//         ),
//       ),
//       child: Column(
//         children: [
//           // En-tête moderne du drawer
//           Container(
//             height: 200,
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//                 colors: [
//                   AppColors.primaryColor,
//                   AppColors.accentColor.withOpacity(0.8),
//                 ],
//               ),
//               borderRadius: const BorderRadius.only(
//                 topRight: Radius.circular(20),
//               ),
//             ),
//             child: SafeArea(
//               child: Padding(
//                 padding: const EdgeInsets.all(20),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Container(
//                       padding: const EdgeInsets.all(12),
//                       decoration: BoxDecoration(
//                         color: Colors.white.withOpacity(0.2),
//                         borderRadius: BorderRadius.circular(16),
//                       ),
//                       child: Image.asset(
//                         'assets/a.png',
//                         width: 32,
//                         height: 32,
//                       ),
//                     ),
//                     const SizedBox(height: 16),
//                     Text(
//                       'AQA Sports',
//                       style: GoogleFonts.poppins(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: AppColors.white,
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
          
//           // Options du drawer
//           Expanded(
//             child: ListView(
//               padding: const EdgeInsets.symmetric(vertical: 20),
//               children: [
//                 _buildDrawerItem(
//                   Icons.dashboard_rounded,
//                   'Tableau de Bord',
//                   () => Navigator.pop(context),
//                 ),
//                 _buildDrawerItem(
//                   Icons.settings_rounded,
//                   'Paramètres',
//                   () {},
//                 ),
//                 _buildDrawerItem(
//                   Icons.help_outline_rounded,
//                   'Aide',
//                   _showHelpDialog,
//                 ),
//                 const Divider(height: 40),
//                 _buildDrawerItem(
//                   Icons.logout_rounded,
//                   'Déconnexion',
//                   () async {
//                     await FirebaseAuth.instance.signOut();
//                     Navigator.pushReplacementNamed(context, '/login');
//                   },
//                   isDestructive: true,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildDrawerItem(
//     IconData icon,
//     String title,
//     VoidCallback onTap, {
//     bool isDestructive = false,
//   }) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
//       child: ListTile(
//         leading: Container(
//           padding: const EdgeInsets.all(8),
//           decoration: BoxDecoration(
//             color: isDestructive 
//                 ? Colors.red.withOpacity(0.1)
//                 : AppColors.primaryColor.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(12),
//           ),
//           child: Icon(
//             icon,
//             color: isDestructive ? Colors.red : AppColors.primaryColor,
//             size: 20,
//           ),
//         ),
//         title: Text(
//           title,
//           style: GoogleFonts.poppins(
//             fontSize: 16,
//             fontWeight: FontWeight.w500,
//             color: isDestructive ? Colors.red : AppColors.textColor,
//           ),
//         ),
//         shape: RoundedRectangleBorder(
//           borderRadius: BorderRadius.circular(12),
//         ),
//         onTap: onTap,
//       ),
//     );
//   }
// }



import 'package:aqa_app/Adherents_management.dart';
import 'package:aqa_app/App_Colors.dart';
import 'package:aqa_app/Coachs_Management.dart';
import 'package:aqa_app/Group_Management.dart';
import 'package:aqa_app/Manage_Phases_Page.dart';
import 'package:aqa_app/Piscines_Management.dart';
import 'package:aqa_app/Ranking_Page.dart';
import 'package:aqa_app/Store_Page.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fl_chart/fl_chart.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> 
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;
  
  int totalAdherents = 0;
  int totalCoaches = 0;
  int totalPiscines = 0;
  int totalGroupes = 0;
  bool isLoadingStats = true;
  Map<String, int> adherentsEvolution = {};

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
    
    _animationController.forward();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    try {
      final adherentsSnapshot = await FirebaseFirestore.instance
          .collection('adherents')
          .get();
      
      final coachesSnapshot = await FirebaseFirestore.instance
          .collection('coaches')
          .get();
      
      final piscinesSnapshot = await FirebaseFirestore.instance
          .collection('piscines')
          .get();

      final groupesSnapshot = await FirebaseFirestore.instance
          .collection('groupes')
          .get();

      // Calcul de l'évolution par mois (cumulatif)
      Map<String, int> evolution = {};
      List<DateTime> allDates = [];
      
      for (var doc in adherentsSnapshot.docs) {
        final timestamp = doc.data()['timestamp'] as Timestamp?;
        if (timestamp != null) {
          allDates.add(timestamp.toDate());
        }
      }

      // Trier les dates
      allDates.sort();

      // Créer une évolution cumulative
      if (allDates.isNotEmpty) {
        final oldestDate = allDates.first;
        final newestDate = DateTime.now();
        
        // Générer les 6 derniers mois
        List<DateTime> last6Months = [];
        for (int i = 5; i >= 0; i--) {
          final date = DateTime(newestDate.year, newestDate.month - i, 1);
          last6Months.add(date);
        }

        // Calculer le cumul pour chaque mois
        for (var monthDate in last6Months) {
          final monthKey = '${monthDate.month.toString().padLeft(2, '0')}/${monthDate.year}';
          final countUpToMonth = allDates.where((date) {
            return date.isBefore(DateTime(monthDate.year, monthDate.month + 1, 1));
          }).length;
          evolution[monthKey] = countUpToMonth;
        }
      }

      setState(() {
        totalAdherents = adherentsSnapshot.docs.length;
        totalCoaches = coachesSnapshot.docs.length;
        totalPiscines = piscinesSnapshot.docs.length;
        totalGroupes = groupesSnapshot.docs.length;
        adherentsEvolution = evolution;
        isLoadingStats = false;
      });
    } catch (e) {
      print('Erreur lors du chargement des statistiques: $e');
      setState(() {
        isLoadingStats = false;
      });
    }
  }

  @override
  void dispose() {
    if (_animationController.isAnimating) {
      _animationController.stop();
    }
    _animationController.dispose();
    super.dispose();
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (context) {
        final isMobile = MediaQuery.of(context).size.width < 600;
        return Dialog(
          backgroundColor: Colors.white.withOpacity(0.95),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 3,
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: Tween<double>(begin: 0.95, end: 1.0).animate(CurvedAnimation(
                parent: _animationController,
                curve: Curves.easeOut,
              )),
              child: Padding(
                padding: EdgeInsets.all(isMobile ? 16 : 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Aide',
                          style: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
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
                    Text(
                      'AQA Sports App',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textColor,
                      ),
                    ),
                    Text(
                      'Version 1.2, September 2025',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.secondaryTextColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Website: aqasports.pro',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.accentColor,
                        decoration: TextDecoration.underline,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'L\application est en cours de mise à jour',
                      style: GoogleFonts.poppins(
                        fontSize: 12,
                        color: AppColors.secondaryTextColor,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Align(
                      alignment: Alignment.centerRight,
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accentColor,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        child: Text(
                          'Fermer',
                          style: GoogleFonts.poppins(
                            fontSize: 12,
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;
    final isMobile = screenWidth < 600;
    
    int crossAxisCount;
    if (screenWidth < 400) {
      crossAxisCount = 2;
    } else if (screenWidth < 600) {
      crossAxisCount = 3;
    } else if (screenWidth < 900) {
      crossAxisCount = 4;
    } else {
      crossAxisCount = 5;
    }

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: screenHeight * 0.25,
            floating: false,
            pinned: true,
            elevation: 0,
            backgroundColor: AppColors.primaryColor,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.primaryColor,
                      AppColors.primaryColor.withOpacity(0.8),
                      AppColors.accentColor.withOpacity(0.6),
                    ],
                  ),
                ),
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 40),
                        FadeTransition(
                          opacity: _fadeAnimation,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: Image.asset(
                                  'assets/a.png',
                                  width: isMobile ? 32 : 40,
                                  height: isMobile ? 32 : 40,
                                ),
                              ),
                              const SizedBox(width: 16),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'AQA Sports',
                                      style: GoogleFonts.poppins(
                                        fontSize: isMobile ? 24 : 32,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.white,
                                      ),
                                    ),
                                    Text(
                                      'Tableau de Bord',
                                      style: GoogleFonts.poppins(
                                        fontSize: isMobile ? 14 : 16,
                                        color: AppColors.white.withOpacity(0.8),
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            leading: Builder(
              builder: (context) => Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Icon(Icons.menu, color: AppColors.white),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
            ),
            actions: [
              Container(
                margin: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: IconButton(
                  icon: Icon(Icons.notifications_outlined, color: AppColors.white),
                  onPressed: () {},
                ),
              ),
            ],
          ),
          
          SliverPadding(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.05,
              vertical: 20,
            ),
            sliver: SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: FadeTransition(
                  opacity: _fadeAnimation,
                  child: SlideTransition(
                    position: _slideAnimation,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Section de bienvenue
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(20),
                          margin: const EdgeInsets.only(bottom: 24),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                AppColors.white,
                                AppColors.white.withOpacity(0.9),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bienvenue',
                                style: GoogleFonts.poppins(
                                  fontSize: isMobile ? 20 : 24,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.textColor,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Gérez votre centre aquatique facilement وفقكم الله ',
                                style: GoogleFonts.poppins(
                                  fontSize: isMobile ? 14 : 16,
                                  color: AppColors.textColor.withOpacity(0.7),
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Graphique d'évolution
                        if (!isLoadingStats && adherentsEvolution.isNotEmpty)
                          _buildEvolutionChart(isMobile),
                        
                        const SizedBox(height: 24),
                        
                        // Titre de la section
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: Text(
                            'Actions Rapides',
                            style: GoogleFonts.poppins(
                              fontSize: isMobile ? 18 : 22,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textColor,
                            ),
                          ),
                        ),
                        
                        // Grille d'actions
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: crossAxisCount,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.0,
                          ),
                          itemCount: _getActionItems().length,
                          itemBuilder: (context, index) {
                            final item = _getActionItems()[index];
                            return _buildModernActionButton(
                              item['title'],
                              item['icon'],
                              item['color'],
                              item['gradient'],
                              item['onPressed'],
                              item['count'],
                              index,
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      drawer: _buildModernDrawer(context, isMobile),
    );
  }

  Widget _buildEvolutionChart(bool isMobile) {
    final entries = adherentsEvolution.entries.toList();
    if (entries.isEmpty) return const SizedBox.shrink();
    
    final maxValue = entries.map((e) => e.value).reduce((a, b) => a > b ? a : b).toDouble();
    final minValue = entries.map((e) => e.value).reduce((a, b) => a < b ? a : b).toDouble();
    
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 28),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.white,
            AppColors.accentColor.withOpacity(0.02),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.accentColor.withOpacity(0.08),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
        border: Border.all(
          color: AppColors.accentColor.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.accentColor,
                      AppColors.accentColor.withOpacity(0.7),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.accentColor.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  Icons.trending_up_rounded,
                  color: Colors.white,
                  size: isMobile ? 22 : 26,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Évolution des Adhérents',
                      style: GoogleFonts.poppins(
                        fontSize: isMobile ? 17 : 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textColor,
                        letterSpacing: -0.5,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            '6 derniers mois',
                            style: GoogleFonts.poppins(
                              fontSize: isMobile ? 11 : 12,
                              color: AppColors.accentColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          'Total: ${entries.last.value}',
                          style: GoogleFonts.poppins(
                            fontSize: isMobile ? 12 : 13,
                            color: AppColors.secondaryTextColor,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: isMobile ? 200 : 240,
            child: LineChart(
              LineChartData(
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: maxValue > 10 ? (maxValue / 5).ceilToDouble() : 2,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: AppColors.secondaryTextColor.withOpacity(0.08),
                      strokeWidth: 1.5,
                      dashArray: [8, 4],
                    );
                  },
                ),
                titlesData: FlTitlesData(
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 42,
                      interval: maxValue > 10 ? (maxValue / 5).ceilToDouble() : 2,
                      getTitlesWidget: (value, meta) {
                        if (value == meta.max || value == meta.min) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: Text(
                            value.toInt().toString(),
                            style: GoogleFonts.poppins(
                              fontSize: isMobile ? 11 : 12,
                              color: AppColors.secondaryTextColor,
                              fontWeight: FontWeight.w500,
                            ),
                            textAlign: TextAlign.right,
                          ),
                        );
                      },
                    ),
                  ),
                  rightTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 36,
                      interval: 1,
                      getTitlesWidget: (value, meta) {
                        final index = value.toInt();
                        if (index >= 0 && index < entries.length) {
                          // Afficher seulement 1 mois sur 2 pour mobile
                          if (isMobile && index % 2 != 0 && entries.length > 4) {
                            return const SizedBox.shrink();
                          }
                          
                          final monthYear = entries[index].key;
                          final parts = monthYear.split('/');
                          final months = ['Jan', 'Fév', 'Mar', 'Avr', 'Mai', 'Jun', 
                                        'Jul', 'Aoû', 'Sep', 'Oct', 'Nov', 'Déc'];
                          final monthName = months[int.parse(parts[0]) - 1];
                          
                          return Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text(
                              monthName,
                              style: GoogleFonts.poppins(
                                fontSize: isMobile ? 10 : 12,
                                color: AppColors.secondaryTextColor,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.3,
                              ),
                            ),
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(
                      color: AppColors.secondaryTextColor.withOpacity(0.15),
                      width: 2,
                    ),
                    left: BorderSide(
                      color: AppColors.secondaryTextColor.withOpacity(0.15),
                      width: 2,
                    ),
                  ),
                ),
                minX: 0,
                maxX: (entries.length - 1).toDouble(),
                minY: minValue > 0 ? (minValue * 0.8) : 0,
                maxY: maxValue * 1.15,
                lineBarsData: [
                  LineChartBarData(
                    spots: entries
                        .asMap()
                        .entries
                        .map((e) => FlSpot(e.key.toDouble(), e.value.value.toDouble()))
                        .toList(),
                    isCurved: true,
                    curveSmoothness: 0.35,
                    gradient: LinearGradient(
                      colors: [
                        AppColors.accentColor,
                        AppColors.accentColor.withOpacity(0.7),
                      ],
                    ),
                    barWidth: 4,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: 6,
                          color: Colors.white,
                          strokeWidth: 3,
                          strokeColor: AppColors.accentColor,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      gradient: LinearGradient(
                        colors: [
                          AppColors.accentColor.withOpacity(0.25),
                          AppColors.accentColor.withOpacity(0.05),
                          AppColors.accentColor.withOpacity(0.01),
                        ],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                    shadow: Shadow(
                      color: AppColors.accentColor.withOpacity(0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                  //  tooltipBgColor: AppColors.primaryColor.withOpacity(0.95),
                    tooltipRoundedRadius: 12,
                    tooltipPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    tooltipMargin: 16,
                    getTooltipItems: (List<LineBarSpot> touchedSpots) {
                      return touchedSpots.map((LineBarSpot touchedSpot) {
                        final index = touchedSpot.x.toInt();
                        final monthYear = entries[index].key;
                        final parts = monthYear.split('/');
                        final months = ['Janvier', 'Février', 'Mars', 'Avril', 'Mai', 'Juin', 
                                      'Juillet', 'Août', 'Septembre', 'Octobre', 'Novembre', 'Décembre'];
                        final monthName = months[int.parse(parts[0]) - 1];
                        
                        return LineTooltipItem(
                          '$monthName ${parts[1]}\n',
                          GoogleFonts.poppins(
                            color: Colors.white.withOpacity(0.8),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                          ),
                          children: [
                            TextSpan(
                              text: '${touchedSpot.y.toInt()} adhérents',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontWeight: FontWeight.w700,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        );
                      }).toList();
                    },
                  ),
                  touchCallback: (FlTouchEvent event, LineTouchResponse? touchResponse) {
                    // Animation au toucher
                  },
                  handleBuiltInTouches: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<Map<String, dynamic>> _getActionItems() {
    return [
      {
        'title': 'Adhérents',
        'icon': Icons.people_rounded,
        'color': AppColors.accentColor,
        'gradient': [AppColors.accentColor, AppColors.accentColor.withOpacity(0.7)],
        'count': isLoadingStats ? null : totalAdherents,
        'onPressed': () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => AdherentsManagement(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          ),
        ),
      },
      {
        'title': 'Piscines',
        'icon': Icons.pool_rounded,
        'color': AppColors.successColor,
        'gradient': [AppColors.successColor, AppColors.successColor.withOpacity(0.7)],
        'count': isLoadingStats ? null : totalPiscines,
        'onPressed': () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const PiscineManagementPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          ),
        ),
      },
      {
        'title': 'Coachs',
        'icon': Icons.person_rounded,
        'color': const Color.fromARGB(255, 236, 29, 29),
        'gradient': [const Color.fromARGB(255, 236, 29, 29), const Color.fromARGB(255, 200, 25, 25)],
        'count': isLoadingStats ? null : totalCoaches,
        'onPressed': () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const CoachManagementPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          ),
        ),
      },
      {
        'title': 'Groupes',
        'icon': Icons.groups_rounded,
        'color': AppColors.alternativeAccent,
        'gradient': [AppColors.alternativeAccent, AppColors.alternativeAccent.withOpacity(0.7)],
        'count': isLoadingStats ? null : totalGroupes,
        'onPressed': () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const GroupManagementPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          ),
        ),
      },
      {
        'title': 'Chapitres',
        'icon': Icons.book_rounded,
        'color': AppColors.secondaryColor,
        'gradient': [AppColors.secondaryColor, AppColors.secondaryColor.withOpacity(0.7)],
        'count': null,
        'onPressed': () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const ManagePhasesPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          ),
        ),
      },
      {
        'title': 'Classement',
        'icon': Icons.flag_rounded,
        'color': const Color.fromARGB(255, 6, 166, 240),
        'gradient': [const Color.fromARGB(255, 6, 166, 240), const Color.fromARGB(255, 4, 120, 180)],
        'count': null,
        'onPressed': () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const RankingPage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          ),
        ),
      },
      {
        'title': 'AQA Store',
        'icon': Icons.store_rounded,
        'color': const Color.fromARGB(255, 11, 104, 68),
        'gradient': [const Color.fromARGB(255, 20, 190, 4), const Color.fromARGB(255, 4, 120, 180)],
        'count': null,
        'onPressed': () => Navigator.push(
          context,
          PageRouteBuilder(
            pageBuilder: (context, animation, secondaryAnimation) => const StorePage(),
            transitionsBuilder: (context, animation, secondaryAnimation, child) {
              return SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(1.0, 0.0),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              );
            },
          ),
        ),
      },
    ];
  }

  Widget _buildModernActionButton(
    String title,
    IconData icon,
    Color color,
    List<Color> gradient,
    VoidCallback? onPressed,
    int? count,
    int index,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final isMobile = screenWidth < 600;
    
    return AnimatedContainer(
      duration: Duration(milliseconds: 300 + (index * 100)),
      child: Material(
        elevation: 6,
        borderRadius: BorderRadius.circular(16),
        shadowColor: color.withOpacity(0.25),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: gradient,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              children: [
                // Badge de compteur en haut à droite
                if (count != null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.95),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Text(
                        count.toString(),
                        style: GoogleFonts.poppins(
                          fontSize: isMobile ? 11 : 13,
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                    ),
                  ),
                // Effet de brillance
                if (count == null)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                // Contenu principal
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.25),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.3),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          icon,
                          size: isMobile ? 32 : 36,
                          color: AppColors.white,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        textAlign: TextAlign.center,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.poppins(
                          fontSize: isMobile ? 12 : 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.white,
                          letterSpacing: 0.3,
                        ),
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

  Widget _buildModernDrawer(BuildContext context, bool isMobile) {
    return Drawer(
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topRight: Radius.circular(20),
          bottomRight: Radius.circular(20),
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 200,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primaryColor,
                  AppColors.accentColor.withOpacity(0.8),
                ],
              ),
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(20),
              ),
            ),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Image.asset(
                        'assets/a.png',
                        width: 32,
                        height: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'AQA Sports',
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 20),
              children: [
                _buildDrawerItem(
                  Icons.dashboard_rounded,
                  'Tableau de Bord',
                  () => Navigator.pop(context),
                ),
                _buildDrawerItem(
                  Icons.settings_rounded,
                  'Paramètres',
                  () {},
                ),
                _buildDrawerItem(
                  Icons.help_outline_rounded,
                  'Aide',
                  _showHelpDialog,
                ),
                const Divider(height: 40),
                _buildDrawerItem(
                  Icons.logout_rounded,
                  'Déconnexion',
                  () async {
                    await FirebaseAuth.instance.signOut();
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                  isDestructive: true,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(
    IconData icon,
    String title,
    VoidCallback onTap, {
    bool isDestructive = false,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: isDestructive 
                ? Colors.red.withOpacity(0.1)
                : AppColors.primaryColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: isDestructive ? Colors.red : AppColors.primaryColor,
            size: 20,
          ),
        ),
        title: Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: isDestructive ? Colors.red : AppColors.textColor,
          ),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        onTap: onTap,
      ),
    );
  }
}