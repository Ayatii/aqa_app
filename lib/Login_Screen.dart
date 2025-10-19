// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   _LoginScreenState createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen>
//     with TickerProviderStateMixin {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   bool _isLoading = false;
//   bool _obscurePassword = true;

//   late AnimationController _controller;
//   late Animation<double> _animation;

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     );
//     _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
//     _controller.forward();
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }

//   Future<void> _signInWithEmailAndPassword() async {
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       await _auth.signInWithEmailAndPassword(
//         email: _emailController.text.trim(),
//         password: _passwordController.text.trim(),
//       );
//       Navigator.pushReplacementNamed(context, '/dashboard_page');
//     } on FirebaseAuthException catch (e) {
//       String errorMessage = 'Erreur lors de la connexion';
//       switch (e.code) {
//         case 'user-not-found':
//           errorMessage = 'Aucun utilisateur trouvé pour cet e-mail.';
//           break;
//         case 'wrong-password':
//           errorMessage = 'Mot de passe incorrect.';
//           break;
//         case 'invalid-credential':
//           errorMessage = 'Les informations d\'identification sont incorrectes ou ont expiré.';
//           break;
//         case 'too-many-requests':
//           errorMessage = 'Trop de tentatives. Veuillez réessayer plus tard.';
//           break;
//         default:
//           errorMessage = 'Erreur : ${e.message}';
//       }
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(errorMessage)),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Une erreur inattendue est survenue : $e')),
//       );
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         children: [
//           // Fond noir
//           Container(
//             color: Colors.black,
//           ),
//           Center(
//             child: SingleChildScrollView(
//               padding: EdgeInsets.all(16),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   // Logo image remplaçant l'icône
//                   ScaleTransition(
//                     scale: _animation,
//                     child: Image.asset(
//                       'assets/default_avatar.png', // Chemin de l'image
//                       width: 180,
//                       height: 180,
//                       fit: BoxFit.contain,
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                   FadeTransition(
//                     opacity: _animation,
//                     child: Text(
//                       'Bienvenue AQA Team ',
//                       style: TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.blue, // Texte bleu pour correspondre au logo
//                       ),
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                   Text(
//                     'Gestion des Adhérents',
//                     style: TextStyle(
//                       fontSize: 24,
//                       color: Colors.blue[200], // Bleu clair pour le sous-titre
//                     ),
//                   ),
//                   SizedBox(height: 30),
//                   Text(
//                     'Connectez-vous pour continuer',
//                     style: TextStyle(
//                       fontSize: 16,
//                       color: Colors.blue[100], // Bleu très clair pour le texte supplémentaire
//                     ),
//                   ),
//                   SizedBox(height: 30),
//                   TextFormField(
//                     controller: _emailController,
//                     keyboardType: TextInputType.emailAddress,
//                     style: TextStyle(color: Colors.blue[200]),
//                     decoration: InputDecoration(
//                       labelText: 'E-mail',
//                       labelStyle: TextStyle(color: Colors.blue[200]),
//                       prefixIcon: Icon(Icons.email, color: Colors.blue[200]),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide.none,
//                       ),
//                       filled: true,
//                       fillColor: Colors.black12,
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(color: Colors.blue[100]!, width: 1),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(color: Colors.blue, width: 2),
//                       ),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer un e-mail';
//                       }
//                       return null;
//                     },
//                   ),
//                   SizedBox(height: 20),
//                   TextFormField(
//                     controller: _passwordController,
//                     obscureText: _obscurePassword,
//                     style: TextStyle(color: Colors.blue[200]),
//                     decoration: InputDecoration(
//                       labelText: 'Mot de passe',
//                       labelStyle: TextStyle(color: Colors.blue[200]),
//                       prefixIcon: Icon(Icons.lock, color: Colors.blue[200]),
//                       suffixIcon: IconButton(
//                         icon: Icon(
//                           _obscurePassword
//                               ? Icons.visibility_off
//                               : Icons.visibility,
//                           color: Colors.blue[200],
//                         ),
//                         onPressed: () {
//                           setState(() {
//                             _obscurePassword = !_obscurePassword;
//                           });
//                         },
//                       ),
//                       border: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide.none,
//                       ),
//                       filled: true,
//                       fillColor: Colors.black12,
//                       enabledBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(color: Colors.blue[100]!, width: 1),
//                       ),
//                       focusedBorder: OutlineInputBorder(
//                         borderRadius: BorderRadius.circular(12),
//                         borderSide: BorderSide(color: Colors.blue, width: 2),
//                       ),
//                     ),
//                     validator: (value) {
//                       if (value == null || value.isEmpty) {
//                         return 'Veuillez entrer un mot de passe';
//                       }
//                       return null;
//                     },
//                   ),
//                   SizedBox(height: 20),
//                   _isLoading
//                       ? CircularProgressIndicator(
//                           valueColor: AlwaysStoppedAnimation(Colors.blue),
//                         )
//                       : ElevatedButton(
//                           onPressed: _signInWithEmailAndPassword,
//                           style: ElevatedButton.styleFrom(
//                             foregroundColor: Colors.black,
//                             backgroundColor: Colors.blue,
//                             padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             elevation: 4,
//                             shadowColor: Colors.blue[900],
//                           ),
//                           child: Text(
//                             'Se connecter',
//                             style: TextStyle(
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                   SizedBox(height: 20),
//                   TextButton(
//                     onPressed: () async {
//                       final email = _emailController.text.trim();
//                       if (email.isNotEmpty) {
//                         try {
//                           await _auth.sendPasswordResetEmail(email: email);
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: Text(
//                                 'Un e-mail de réinitialisation a été envoyé.',
//                                 style: TextStyle(color: Colors.blue[200]),
//                               ),
//                             ),
//                           );
//                         } catch (e) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: Text(
//                                 'Échec de l\'envoi de l\'e-mail de réinitialisation.',
//                                 style: TextStyle(color: Colors.blue[200]),
//                               ),
//                             ),
//                           );
//                         }
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(
//                             content: Text(
//                               'Veuillez entrer votre e-mail.',
//                               style: TextStyle(color: Colors.blue[200]),
//                             ),
//                           ),
//                         );
//                       }
//                     },
//                     child: Text(
//                       'Mot de passe oublié ?',
//                       style: TextStyle(color: Colors.blue[200]),
//                     ),
//                   ),
//                   SizedBox(height: 20),
//                   Text(
//                     'Created By A.Tahar © 2025',
//                     style: TextStyle(
//                       color: Colors.blue[100],
//                       fontStyle: FontStyle.italic,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }


// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'dart:math';
// import 'dart:async';

// class LoginScreen extends StatefulWidget {
//   const LoginScreen({super.key});

//   @override
//   _LoginScreenState createState() => _LoginScreenState();
// }

// class _LoginScreenState extends State<LoginScreen>
//     with TickerProviderStateMixin {
//   final FirebaseAuth _auth = FirebaseAuth.instance;
//   final TextEditingController _emailController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   bool _isLoading = false;
//   bool _obscurePassword = true;

//   // Animation pour le contenu principal
//   late AnimationController _controller;
//   late Animation<double> _animation;

//   // Animation pour les logos flottants
//   final List<FloatingLogo> _logos = [];
//   Timer? _spawnTimer;
//   final Random _random = Random();
//   bool _isInitialized = false;
//   int _uniqueIdCounter = 0; // Compteur pour garantir l'unicité
  
//   // Configuration identique au SplashScreen
//   static const List<double> sizes = [30, 50, 70, 90, 110, 130];
//   static const double minOpacity = 0.1;
//   static const double maxOpacity = 0.5;
//   static const int minDurationSeconds = 10;
//   static const int maxDurationSeconds = 20;
//   static const int lanesCount = 12;
  
//   final List<double> _laneLastY = List.filled(12, -9999);

//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(
//       duration: const Duration(seconds: 2),
//       vsync: this,
//     );
//     _animation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
//     _controller.forward();
//   }

//   @override
//   void didChangeDependencies() {
//     super.didChangeDependencies();
    
//     if (!_isInitialized) {
//       _isInitialized = true;
//       _initializeAnimations();
//     }
//   }
  
//   void _initializeAnimations() {
//     _prefillLogos(150);
//     _startContinuousSpawning();
//   }
  
//   void _prefillLogos(int count) {
//     if (!mounted) return;
    
//     final screenHeight = MediaQuery.of(context).size.height;
    
//     for (int i = 0; i < count; i++) {
//       final yOffset = _random.nextDouble() * screenHeight;
//       _spawnLogo(yOffset: yOffset);
//     }
//   }
  
//   void _startContinuousSpawning() {
//     if (!mounted) return;
    
//     void spawn() {
//       if (!mounted) return;
      
//       final burstCount = 1 + _random.nextInt(2); // Moins intense que le splash
//       for (int i = 0; i < burstCount; i++) {
//         _spawnLogo();
//       }
      
//       final delay = 200 + _random.nextInt(100); // Plus lent
//       _spawnTimer = Timer(Duration(milliseconds: delay), spawn);
//     }
    
//     spawn();
//   }
  
//   void _spawnLogo({double yOffset = 0}) {
//     if (!mounted) return;
    
//     final screenSize = MediaQuery.of(context).size;
//     final size = sizes[_random.nextInt(sizes.length)];
    
//     double opacity = minOpacity + _random.nextDouble() * (maxOpacity - minOpacity);
//     opacity = double.parse(opacity.toStringAsFixed(2));
    
//     final isUpsideDown = _random.nextBool();
    
//     final lane = _random.nextInt(lanesCount);
//     final laneWidth = screenSize.width / lanesCount;
//     final left = laneWidth * lane + (laneWidth - size) / 2;
    
//     final nowY = screenSize.height - yOffset;
//     if (nowY - _laneLastY[lane] < size * 1.5) {
//       return;
//     }
//     _laneLastY[lane] = nowY;
    
//     final duration = (minDurationSeconds + 
//         _random.nextInt(maxDurationSeconds - minDurationSeconds)).toDouble();
    
//     final startY = screenSize.height - yOffset;
//     final endY = -size - 50;
    
//     // ID unique garanti
//     final uniqueId = ++_uniqueIdCounter;
    
//     final logo = FloatingLogo(
//       id: uniqueId,
//       left: left,
//       startY: startY,
//       endY: endY,
//       size: size,
//       opacity: opacity,
//       duration: duration,
//       isUpsideDown: isUpsideDown,
//     );
    
//     if (mounted) {
//       setState(() {
//         _logos.add(logo);
//       });
      
//       Timer(Duration(seconds: duration.toInt() + 1), () {
//         if (mounted) {
//           setState(() {
//             _logos.removeWhere((l) => l.id == logo.id);
//           });
//         }
//       });
//     }
//   }

//   @override
//   void dispose() {
//     _controller.dispose();
//     _spawnTimer?.cancel();
//     super.dispose();
//   }

//   Future<void> _signInWithEmailAndPassword() async {
//     setState(() {
//       _isLoading = true;
//     });

//     try {
//       await _auth.signInWithEmailAndPassword(
//         email: _emailController.text.trim(),
//         password: _passwordController.text.trim(),
//       );
//       Navigator.pushReplacementNamed(context, '/dashboard_page');
//     } on FirebaseAuthException catch (e) {
//       String errorMessage = 'Erreur lors de la connexion';
//       switch (e.code) {
//         case 'user-not-found':
//           errorMessage = 'Aucun utilisateur trouvé pour cet e-mail.';
//           break;
//         case 'wrong-password':
//           errorMessage = 'Mot de passe incorrect.';
//           break;
//         case 'invalid-credential':
//           errorMessage = 'Les informations d\'identification sont incorrectes ou ont expiré.';
//           break;
//         case 'too-many-requests':
//           errorMessage = 'Trop de tentatives. Veuillez réessayer plus tard.';
//           break;
//         default:
//           errorMessage = 'Erreur : ${e.message}';
//       }
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text(errorMessage)),
//       );
//     } catch (e) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text('Une erreur inattendue est survenue : $e')),
//       );
//     } finally {
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.black,
//       body: Stack(
//         children: [
//           // Logos animés en arrière-plan (plus subtils que le splash)
//           if (_isInitialized) 
//             ..._logos.map((logo) => AnimatedLogoWidget(
//               key: ValueKey('login_logo_${logo.id}'), // Clé plus robuste et unique
//               logo: logo,
//             )).toList(),
          
//           // Overlays d'effet
//           _buildOverlays(),
          
//           // Contenu principal
//           Center(
//             child: SingleChildScrollView(
//               padding: const EdgeInsets.all(16),
//               child: Column(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   // Logo principal avec glow
//                   ScaleTransition(
//                     scale: _animation,
//                     child: Container(
//                       padding: const EdgeInsets.all(20),
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         boxShadow: [
//                           BoxShadow(
//                             color: Colors.blue.withOpacity(0.5),
//                             blurRadius: 40,
//                             spreadRadius: 10,
//                           ),
//                           BoxShadow(
//                             color: Colors.blue.withOpacity(0.3),
//                             blurRadius: 80,
//                             spreadRadius: 20,
//                           ),
//                         ],
//                       ),
//                       child: Image.asset(
//                         'assets/a.png',
//                         width: 120,
//                         height: 120,
//                         fit: BoxFit.contain,
//                         errorBuilder: (context, error, stackTrace) {
//                           return Container(
//                             width: 120,
//                             height: 120,
//                             decoration: const BoxDecoration(
//                               shape: BoxShape.circle,
//                               color: Colors.black,
//                             ),
//                             child: const Center(
//                               child: Text(
//                                 'A',
//                                 style: TextStyle(
//                                   fontSize: 60,
//                                   fontWeight: FontWeight.bold,
//                                   color: Colors.blue,
//                                 ),
//                               ),
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                   ),
                  
//                   const SizedBox(height: 20),
                  
//                   FadeTransition(
//                     opacity: _animation,
//                     child: const Text(
//                       'Bienvenue AQA Team',
//                       style: TextStyle(
//                         fontSize: 28,
//                         fontWeight: FontWeight.bold,
//                         color: Colors.blue,
//                       ),
//                     ),
//                   ),
                  
//                   const SizedBox(height: 20),
                  
//                   Text(
//                     'Gestion des Adhérents',
//                     style: TextStyle(
//                       fontSize: 24,
//                       color: Colors.blue[200],
//                     ),
//                   ),
                  
//                   const SizedBox(height: 30),
                  
//                   Text(
//                     'Connectez-vous pour continuer',
//                     style: TextStyle(
//                       fontSize: 16,
//                       color: Colors.blue[100],
//                     ),
//                   ),
                  
//                   const SizedBox(height: 30),
                  
//                   // Champ E-mail
//                   Container(
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.blue.withOpacity(0.1),
//                           blurRadius: 10,
//                           spreadRadius: 2,
//                         ),
//                       ],
//                     ),
//                     child: TextFormField(
//                       controller: _emailController,
//                       keyboardType: TextInputType.emailAddress,
//                       style: TextStyle(color: Colors.blue[200]),
//                       decoration: InputDecoration(
//                         labelText: 'E-mail',
//                         labelStyle: TextStyle(color: Colors.blue[200]),
//                         prefixIcon: Icon(Icons.email, color: Colors.blue[200]),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide.none,
//                         ),
//                         filled: true,
//                         fillColor: Colors.black12,
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.blue[100]!, width: 1),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: const BorderSide(color: Colors.blue, width: 2),
//                         ),
//                       ),
//                     ),
//                   ),
                  
//                   const SizedBox(height: 20),
                  
//                   // Champ Mot de passe
//                   Container(
//                     decoration: BoxDecoration(
//                       borderRadius: BorderRadius.circular(12),
//                       boxShadow: [
//                         BoxShadow(
//                           color: Colors.blue.withOpacity(0.1),
//                           blurRadius: 10,
//                           spreadRadius: 2,
//                         ),
//                       ],
//                     ),
//                     child: TextFormField(
//                       controller: _passwordController,
//                       obscureText: _obscurePassword,
//                       style: TextStyle(color: Colors.blue[200]),
//                       decoration: InputDecoration(
//                         labelText: 'Mot de passe',
//                         labelStyle: TextStyle(color: Colors.blue[200]),
//                         prefixIcon: Icon(Icons.lock, color: Colors.blue[200]),
//                         suffixIcon: IconButton(
//                           icon: Icon(
//                             _obscurePassword
//                                 ? Icons.visibility_off
//                                 : Icons.visibility,
//                             color: Colors.blue[200],
//                           ),
//                           onPressed: () {
//                             setState(() {
//                               _obscurePassword = !_obscurePassword;
//                             });
//                           },
//                         ),
//                         border: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide.none,
//                         ),
//                         filled: true,
//                         fillColor: Colors.black12,
//                         enabledBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: BorderSide(color: Colors.blue[100]!, width: 1),
//                         ),
//                         focusedBorder: OutlineInputBorder(
//                           borderRadius: BorderRadius.circular(12),
//                           borderSide: const BorderSide(color: Colors.blue, width: 2),
//                         ),
//                       ),
//                     ),
//                   ),
                  
//                   const SizedBox(height: 30),
                  
//                   // Bouton de connexion
//                   _isLoading
//                       ? const CircularProgressIndicator(
//                           valueColor: AlwaysStoppedAnimation(Colors.blue),
//                         )
//                       : Container(
//                           decoration: BoxDecoration(
//                             borderRadius: BorderRadius.circular(12),
//                             boxShadow: [
//                               BoxShadow(
//                                 color: Colors.blue.withOpacity(0.3),
//                                 blurRadius: 15,
//                                 spreadRadius: 2,
//                               ),
//                             ],
//                           ),
//                           child: ElevatedButton(
//                             onPressed: _signInWithEmailAndPassword,
//                             style: ElevatedButton.styleFrom(
//                               foregroundColor: Colors.black,
//                               backgroundColor: Colors.blue,
//                               padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 32),
//                               shape: RoundedRectangleBorder(
//                                 borderRadius: BorderRadius.circular(12),
//                               ),
//                               elevation: 0,
//                             ),
//                             child: const Text(
//                               'Se connecter',
//                               style: TextStyle(
//                                 fontSize: 16,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ),
                  
//                   const SizedBox(height: 20),
                  
//                   TextButton(
//                     onPressed: () async {
//                       final email = _emailController.text.trim();
//                       if (email.isNotEmpty) {
//                         try {
//                           await _auth.sendPasswordResetEmail(email: email);
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: Text(
//                                 'Un e-mail de réinitialisation a été envoyé.',
//                                 style: TextStyle(color: Colors.blue[200]),
//                               ),
//                             ),
//                           );
//                         } catch (e) {
//                           ScaffoldMessenger.of(context).showSnackBar(
//                             SnackBar(
//                               content: Text(
//                                 'Échec de l\'envoi de l\'e-mail de réinitialisation.',
//                                 style: TextStyle(color: Colors.blue[200]),
//                               ),
//                             ),
//                           );
//                         }
//                       } else {
//                         ScaffoldMessenger.of(context).showSnackBar(
//                           SnackBar(
//                             content: Text(
//                               'Veuillez entrer votre e-mail.',
//                               style: TextStyle(color: Colors.blue[200]),
//                             ),
//                           ),
//                         );
//                       }
//                     },
//                     child: Text(
//                       'Mot de passe oublié ?',
//                       style: TextStyle(color: Colors.blue[200]),
//                     ),
//                   ),
                  
//                   const SizedBox(height: 20),
                  
//                   Text(
//                     'Created By A.Tahar © 2025',
//                     style: TextStyle(
//                       color: Colors.blue[100],
//                       fontStyle: FontStyle.italic,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
  
//   Widget _buildOverlays() {
//     return Stack(
//       children: [
//         // Vignette extérieure plus subtile
//         Container(
//           decoration: BoxDecoration(
//             gradient: RadialGradient(
//               center: Alignment.center,
//               radius: 1.2,
//               colors: [
//                 Colors.transparent,
//                 Colors.black.withOpacity(0.1),
//                 Colors.black.withOpacity(0.3),
//                 Colors.black.withOpacity(0.6),
//               ],
//               stops: const [0.0, 0.5, 0.8, 1.0],
//             ),
//           ),
//         ),
        
//         // Fade haut et bas
//         Container(
//           decoration: const BoxDecoration(
//             gradient: LinearGradient(
//               begin: Alignment.topCenter,
//               end: Alignment.bottomCenter,
//               colors: [
//                 Colors.black,
//                 Colors.transparent,
//                 Colors.transparent,
//                 Colors.black,
//               ],
//               stops: [0.0, 0.2, 0.8, 1.0],
//             ),
//           ),
//         ),
        
//         // Spot central pour lisibilité
//         Container(
//           decoration: BoxDecoration(
//             gradient: RadialGradient(
//               center: Alignment.center,
//               radius: 0.7,
//               colors: [
//                 Colors.black.withOpacity(0.7),
//                 Colors.black.withOpacity(0.4),
//                 Colors.black.withOpacity(0.2),
//                 Colors.transparent,
//               ],
//               stops: const [0.0, 0.3, 0.6, 1.0],
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

// // Classes réutilisées du SplashScreen
// class FloatingLogo {
//   final int id;
//   final double left;
//   final double startY;
//   final double endY;
//   final double size;
//   final double opacity;
//   final double duration;
//   final bool isUpsideDown;
  
//   FloatingLogo({
//     required this.id,
//     required this.left,
//     required this.startY,
//     required this.endY,
//     required this.size,
//     required this.opacity,
//     required this.duration,
//     required this.isUpsideDown,
//   });
// }

// class AnimatedLogoWidget extends StatefulWidget {
//   final FloatingLogo logo;
  
//   const AnimatedLogoWidget({
//     super.key,
//     required this.logo,
//   });
  
//   @override
//   State<AnimatedLogoWidget> createState() => _AnimatedLogoWidgetState();
// }

// class _AnimatedLogoWidgetState extends State<AnimatedLogoWidget>
//     with SingleTickerProviderStateMixin {
  
//   late AnimationController _controller;
//   late Animation<double> _animation;
  
//   @override
//   void initState() {
//     super.initState();
    
//     _controller = AnimationController(
//       duration: Duration(seconds: widget.logo.duration.toInt()),
//       vsync: this,
//     );
    
//     _animation = Tween<double>(
//       begin: widget.logo.startY,
//       end: widget.logo.endY,
//     ).animate(CurvedAnimation(
//       parent: _controller,
//       curve: Curves.linear,
//     ));
    
//     _controller.forward();
//   }
  
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
  
//   @override
//   Widget build(BuildContext context) {
//     return AnimatedBuilder(
//       animation: _animation,
//       builder: (context, child) {
//         return Positioned(
//           left: widget.logo.left,
//           top: _animation.value,
//           child: Transform.rotate(
//             angle: widget.logo.isUpsideDown ? pi : 0,
//             child: Opacity(
//               opacity: widget.logo.opacity,
//               child: Image.asset(
//                 'assets/a.png',
//                 width: widget.logo.size,
//                 height: widget.logo.size,
//                 fit: BoxFit.contain,
//                 errorBuilder: (context, error, stackTrace) {
//                   return Container(
//                     width: widget.logo.size,
//                     height: widget.logo.size,
//                     decoration: BoxDecoration(
//                       color: Colors.transparent,
//                       border: Border.all(
//                         color: Colors.blue.withOpacity(0.5), 
//                         width: widget.logo.size * 0.02,
//                       ),
//                       borderRadius: BorderRadius.circular(widget.logo.size * 0.1),
//                     ),
//                     child: Center(
//                       child: Text(
//                         'A',
//                         style: TextStyle(
//                           fontSize: widget.logo.size * 0.5,
//                           fontWeight: FontWeight.bold,
//                           color: Colors.blue.withOpacity(0.5),
//                         ),
//                       ),
//                     ),
//                   );
//                 },
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }




import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';
import 'dart:async';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  // Animations multiples pour des effets sophistiqués
  late AnimationController _mainController;
  late AnimationController _pulseController;
  late AnimationController _shimmerController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _slideAnimation;
  late Animation<double> _pulseAnimation;
  late Animation<double> _shimmerAnimation;

  // Animation pour les logos flottants
  final List<FloatingLogo> _logos = [];
  Timer? _spawnTimer;
  final Random _random = Random();
  bool _isInitialized = false;
  int _uniqueIdCounter = 0;
  
  static const List<double> sizes = [25, 40, 55, 70, 85, 100];
  static const double minOpacity = 0.08;
  static const double maxOpacity = 0.4;
  static const int minDurationSeconds = 12;
  static const int maxDurationSeconds = 25;
  static const int lanesCount = 14;
  
  final List<double> _laneLastY = List.filled(14, -9999);

  @override
  void initState() {
    super.initState();
    
    // Controller principal pour l'entrée du contenu
    _mainController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    
    // Controller pour l'effet de pulsation du logo
    _pulseController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    );
    
    // Controller pour l'effet shimmer du titre
    _shimmerController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    );
    
    // Animations
    _fadeAnimation = CurvedAnimation(
      parent: _mainController, 
      curve: Curves.easeOutCubic,
    );
    
    _slideAnimation = Tween<double>(
      begin: 50.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _mainController,
      curve: Curves.easeOutBack,
    ));
    
    _pulseAnimation = Tween<double>(
      begin: 0.95,
      end: 1.05,
    ).animate(CurvedAnimation(
      parent: _pulseController,
      curve: Curves.easeInOut,
    ));
    
    _shimmerAnimation = Tween<double>(
      begin: -1.0,
      end: 2.0,
    ).animate(CurvedAnimation(
      parent: _shimmerController,
      curve: Curves.easeInOut,
    ));
    
    // Démarrer les animations
    _mainController.forward();
    _pulseController.repeat(reverse: true);
    _shimmerController.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    if (!_isInitialized) {
      _isInitialized = true;
      _initializeAnimations();
    }
  }
  
  void _initializeAnimations() {
    _prefillLogos(120);
    _startContinuousSpawning();
  }
  
  void _prefillLogos(int count) {
    if (!mounted) return;
    
    final screenHeight = MediaQuery.of(context).size.height;
    
    for (int i = 0; i < count; i++) {
      final yOffset = _random.nextDouble() * screenHeight;
      _spawnLogo(yOffset: yOffset);
    }
  }
  
  void _startContinuousSpawning() {
    if (!mounted) return;
    
    void spawn() {
      if (!mounted) return;
      
      final burstCount = 1 + _random.nextInt(2);
      for (int i = 0; i < burstCount; i++) {
        _spawnLogo();
      }
      
      final delay = 300 + _random.nextInt(200);
      _spawnTimer = Timer(Duration(milliseconds: delay), spawn);
    }
    
    spawn();
  }
  
  void _spawnLogo({double yOffset = 0}) {
    if (!mounted) return;
    
    final screenSize = MediaQuery.of(context).size;
    final size = sizes[_random.nextInt(sizes.length)];
    
    double opacity = minOpacity + _random.nextDouble() * (maxOpacity - minOpacity);
    opacity = double.parse(opacity.toStringAsFixed(2));
    
    final isUpsideDown = _random.nextBool();
    
    final lane = _random.nextInt(lanesCount);
    final laneWidth = screenSize.width / lanesCount;
    final left = laneWidth * lane + (laneWidth - size) / 2;
    
    final nowY = screenSize.height - yOffset;
    if (nowY - _laneLastY[lane] < size * 2.0) {
      return;
    }
    _laneLastY[lane] = nowY;
    
    final duration = (minDurationSeconds + 
        _random.nextInt(maxDurationSeconds - minDurationSeconds)).toDouble();
    
    final startY = screenSize.height - yOffset;
    final endY = -size - 50;
    
    final uniqueId = ++_uniqueIdCounter;
    
    final logo = FloatingLogo(
      id: uniqueId,
      left: left,
      startY: startY,
      endY: endY,
      size: size,
      opacity: opacity,
      duration: duration,
      isUpsideDown: isUpsideDown,
    );
    
    if (mounted) {
      setState(() {
        _logos.add(logo);
      });
      
      Timer(Duration(seconds: duration.toInt() + 2), () {
        if (mounted) {
          setState(() {
            _logos.removeWhere((l) => l.id == logo.id);
          });
        }
      });
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _pulseController.dispose();
    _shimmerController.dispose();
    _spawnTimer?.cancel();
    super.dispose();
  }

  Future<void> _signInWithEmailAndPassword() async {
    if (!mounted) return;
    
    setState(() {
      _isLoading = true;
    });

    try {
      await _auth.signInWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/dashboard_page');
      }
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;
      
      String errorMessage = 'Erreur lors de la connexion';
      switch (e.code) {
        case 'user-not-found':
          errorMessage = 'Aucun utilisateur trouvé pour cet e-mail.';
          break;
        case 'wrong-password':
          errorMessage = 'Mot de passe incorrect.';
          break;
        case 'invalid-credential':
          errorMessage = 'Les informations d\'identification sont incorrectes ou ont expiré.';
          break;
        case 'too-many-requests':
          errorMessage = 'Trop de tentatives. Veuillez réessayer plus tard.';
          break;
        default:
          errorMessage = 'Erreur : ${e.message}';
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(errorMessage),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.withOpacity(0.8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Une erreur inattendue est survenue : $e'),
          behavior: SnackBarBehavior.floating,
          backgroundColor: Colors.red.withOpacity(0.8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Arrière-plan dégradé sophistiqué
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.3),
                radius: 1.5,
                colors: [
                  const Color(0xFF001122),
                  const Color(0xFF000511),
                  Colors.black,
                ],
                stops: const [0.0, 0.6, 1.0],
              ),
            ),
          ),
          
          // Logos animés en arrière-plan
          if (_isInitialized) 
            ..._logos.map((logo) => AnimatedLogoWidget(
              key: ValueKey('login_logo_${logo.id}'),
              logo: logo,
            )).toList(),
          
          // Overlays d'effet améliorés
          _buildEnhancedOverlays(),
          
          // Contenu principal avec animations
          _buildAnimatedContent(),
        ],
      ),
    );
  }
  
  Widget _buildEnhancedOverlays() {
    return Stack(
      children: [
        // Vignette sophistiquée
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.0,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.05),
                Colors.black.withOpacity(0.15),
                Colors.black.withOpacity(0.4),
                Colors.black.withOpacity(0.7),
              ],
              stops: const [0.0, 0.3, 0.5, 0.8, 1.0],
            ),
          ),
        ),
        
        // Fade doux haut et bas
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xAA000000),
                Colors.transparent,
                Colors.transparent,
                Color(0xAA000000),
              ],
              stops: [0.0, 0.15, 0.85, 1.0],
            ),
          ),
        ),
        
        // Spot central pour la lisibilité
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 0.8,
              colors: [
                Colors.black.withOpacity(0.8),
                Colors.black.withOpacity(0.5),
                Colors.black.withOpacity(0.2),
                Colors.transparent,
              ],
              stops: const [0.0, 0.4, 0.7, 1.0],
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildAnimatedContent() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        child: AnimatedBuilder(
          animation: _mainController,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, _slideAnimation.value),
              child: Opacity(
                opacity: _fadeAnimation.value,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Logo principal avec effets multiples
                    _buildEnhancedLogo(),
                    
                    const SizedBox(height: 30),
                    
                    // Titre avec effet shimmer
                    _buildShimmerTitle(),
                    
                    const SizedBox(height: 15),
                    
                    // Sous-titre avec gradient
                    _buildGradientSubtitle(),
                    
                    const SizedBox(height: 35),
                    
                    // Description avec animation
                    _buildAnimatedDescription(),
                    
                    const SizedBox(height: 40),
                    
                    // Formulaire avec animations
                    _buildAnimatedForm(),
                    
                    const SizedBox(height: 25),
                    
                    // Copyright avec style amélioré
                    _buildStyledCopyright(),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
  
  Widget _buildEnhancedLogo() {
    return AnimatedBuilder(
      animation: _pulseAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _pulseAnimation.value,
          child: Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                // Ombre principale
                BoxShadow(
                  color: const Color(0xFF0080FF).withOpacity(0.4),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
                // Ombre secondaire
                BoxShadow(
                  color: const Color(0xFF00BFFF).withOpacity(0.2),
                  blurRadius: 80,
                  spreadRadius: 15,
                ),
                // Ombre tertiaire pour la profondeur
                BoxShadow(
                  color: Colors.blue.withOpacity(0.1),
                  blurRadius: 120,
                  spreadRadius: 25,
                ),
              ],
              gradient: RadialGradient(
                colors: [
                  Colors.transparent,
                  const Color(0xFF0080FF).withOpacity(0.1),
                ],
              ),
            ),
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: const Color(0xFF0080FF).withOpacity(0.3),
                  width: 2,
                ),
              ),
              child: Image.asset(
                'assets/a.png',
                width: 130,
                height: 130,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 130,
                    height: 130,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: [Color(0xFF0080FF), Color(0xFF00BFFF)],
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        'A',
                        style: TextStyle(
                          fontSize: 70,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              color: Colors.black,
                              blurRadius: 10,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildShimmerTitle() {
    return AnimatedBuilder(
      animation: _shimmerAnimation,
      builder: (context, child) {
        return ShaderMask(
          shaderCallback: (bounds) {
            return LinearGradient(
              colors: const [
                Color(0xFF0080FF),
                Color(0xFF00BFFF),
                Colors.white,
                Color(0xFF00BFFF),
                Color(0xFF0080FF),
              ],
              stops: [
                0.0,
                max(0.0, _shimmerAnimation.value - 0.3),
                _shimmerAnimation.value,
                min(1.0, _shimmerAnimation.value + 0.3),
                1.0,
              ],
            ).createShader(bounds);
          },
          child: const Text(
            'Bienvenue AQA Team',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 1,
            ),
            textAlign: TextAlign.center,
          ),
        );
      },
    );
  }
  
  Widget _buildGradientSubtitle() {
    return ShaderMask(
      shaderCallback: (bounds) => const LinearGradient(
        colors: [
          Color(0xFF4A9EFF),
          Color(0xFF7BB3FF),
        ],
      ).createShader(bounds),
      child: const Text(
        'Gestion des Adhérents',
        style: TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
  
  Widget _buildAnimatedDescription() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1000),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, (1 - value) * 20),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF0080FF).withOpacity(0.3),
                  width: 1,
                ),
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF001122).withOpacity(0.6),
                    const Color(0xFF000511).withOpacity(0.6),
                  ],
                ),
              ),
              child: const Text(
                'Connectez-vous pour continuer',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF7BB3FF),
                  fontWeight: FontWeight.w400,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildAnimatedForm() {
    return Column(
      children: [
        // Champ E-mail amélioré
        _buildEnhancedTextField(
          controller: _emailController,
          labelText: 'E-mail',
          icon: Icons.email_outlined,
          keyboardType: TextInputType.emailAddress,
          delay: 200,
        ),
        
        const SizedBox(height: 20),
        
        // Champ mot de passe amélioré
        _buildEnhancedTextField(
          controller: _passwordController,
          labelText: 'Mot de passe',
          icon: Icons.lock_outline,
          obscureText: _obscurePassword,
          suffixIcon: IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_off : Icons.visibility,
              color: const Color(0xFF7BB3FF),
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
          delay: 400,
        ),
        
        const SizedBox(height: 35),
        
        // Bouton de connexion amélioré
        _buildEnhancedButton(),
        
        const SizedBox(height: 25),
        
        // Lien mot de passe oublié amélioré
        _buildEnhancedForgotPassword(),
      ],
    );
  }
  
  Widget _buildEnhancedTextField({
    required TextEditingController controller,
    required String labelText,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    required int delay,
  }) {
    return TweenAnimationBuilder<double>(
      duration: Duration(milliseconds: 800 + delay),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, (1 - value) * 30),
          child: Opacity(
            opacity: value,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF0080FF).withOpacity(0.1),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF001122).withOpacity(0.8),
                    const Color(0xFF000511).withOpacity(0.8),
                  ],
                ),
                border: Border.all(
                  color: const Color(0xFF0080FF).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: TextFormField(
                controller: controller,
                keyboardType: keyboardType,
                obscureText: obscureText,
                style: const TextStyle(
                  color: Color(0xFF7BB3FF),
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  labelText: labelText,
                  labelStyle: TextStyle(
                    color: const Color(0xFF7BB3FF).withOpacity(0.8),
                  ),
                  prefixIcon: Icon(
                    icon,
                    color: const Color(0xFF0080FF),
                  ),
                  suffixIcon: suffixIcon,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  filled: true,
                  fillColor: Colors.transparent,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildEnhancedButton() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1200),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Transform.scale(
          scale: value,
          child: _isLoading
              ? Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0080FF), Color(0xFF00BFFF)],
                    ),
                  ),
                  child: const Center(
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 3,
                      ),
                    ),
                  ),
                )
              : Container(
                  width: double.infinity,
                  height: 56,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF0080FF), Color(0xFF00BFFF)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF0080FF).withOpacity(0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: ElevatedButton(
                    onPressed: _signInWithEmailAndPassword,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Text(
                      'Se connecter',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                ),
        );
      },
    );
  }
  
  Widget _buildEnhancedForgotPassword() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1400),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: TextButton(
            onPressed: () async {
              final email = _emailController.text.trim();
              if (email.isNotEmpty) {
                try {
                  await _auth.sendPasswordResetEmail(email: email);
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                          'Un e-mail de réinitialisation a été envoyé.',
                          style: TextStyle(color: Colors.white),
                        ),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Colors.green.withOpacity(0.8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  }
                } catch (e) {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text(
                          'Échec de l\'envoi de l\'e-mail de réinitialisation.',
                          style: TextStyle(color: Colors.white),
                        ),
                        behavior: SnackBarBehavior.floating,
                        backgroundColor: Colors.red.withOpacity(0.8),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    );
                  }
                }
              } else {
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: const Text(
                        'Veuillez entrer votre e-mail.',
                        style: TextStyle(color: Colors.white),
                      ),
                      behavior: SnackBarBehavior.floating,
                      backgroundColor: Colors.orange.withOpacity(0.8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  );
                }
              }
            },
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: const Color(0xFF0080FF).withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: const Text(
                'Mot de passe oublié ?',
                style: TextStyle(
                  color: Color(0xFF7BB3FF),
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildStyledCopyright() {
    return TweenAnimationBuilder<double>(
      duration: const Duration(milliseconds: 1600),
      tween: Tween(begin: 0.0, end: 1.0),
      builder: (context, value, child) {
        return Opacity(
          opacity: value * 0.7,
          child: Container(
            margin: const EdgeInsets.only(top: 20),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: const Color(0xFF0080FF).withOpacity(0.2),
                width: 1,
              ),
            ),
            child: const Text(
              'Created By AYATI Tahar & AQA TEAM © 2025',
              style: TextStyle(
                color: Color(0xFF4A9EFF),
                fontStyle: FontStyle.italic,
                fontSize: 13,
                letterSpacing: 0.5,
              ),
            ),
          ),
        );
      },
    );
  }
}

// Classes réutilisées
class FloatingLogo {
  final int id;
  final double left;
  final double startY;
  final double endY;
  final double size;
  final double opacity;
  final double duration;
  final bool isUpsideDown;
  
  FloatingLogo({
    required this.id,
    required this.left,
    required this.startY,
    required this.endY,
    required this.size,
    required this.opacity,
    required this.duration,
    required this.isUpsideDown,
  });
}

class AnimatedLogoWidget extends StatefulWidget {
  final FloatingLogo logo;
  
  const AnimatedLogoWidget({
    super.key,
    required this.logo,
  });
  
  @override
  State<AnimatedLogoWidget> createState() => _AnimatedLogoWidgetState();
}

class _AnimatedLogoWidgetState extends State<AnimatedLogoWidget>
    with SingleTickerProviderStateMixin {
  
  late AnimationController _controller;
  late Animation<double> _animation;
  
  @override
  void initState() {
    super.initState();
    
    _controller = AnimationController(
      duration: Duration(seconds: widget.logo.duration.toInt()),
      vsync: this,
    );
    
    _animation = Tween<double>(
      begin: widget.logo.startY,
      end: widget.logo.endY,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.linear,
    ));
    
    _controller.forward();
  }
  
  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Positioned(
          left: widget.logo.left,
          top: _animation.value,
          child: Transform.rotate(
            angle: widget.logo.isUpsideDown ? pi : 0,
            child: Opacity(
              opacity: widget.logo.opacity,
              child: Image.asset(
                'assets/a.png',
                width: widget.logo.size,
                height: widget.logo.size,
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: widget.logo.size,
                    height: widget.logo.size,
                    decoration: BoxDecoration(
                      color: Colors.transparent,
                      border: Border.all(
                        color: const Color(0xFF0080FF).withOpacity(0.3), 
                        width: widget.logo.size * 0.02,
                      ),
                      borderRadius: BorderRadius.circular(widget.logo.size * 0.1),
                    ),
                    child: Center(
                      child: Text(
                        'A',
                        style: TextStyle(
                          fontSize: widget.logo.size * 0.5,
                          fontWeight: FontWeight.bold,
                          color: const Color(0xFF0080FF).withOpacity(0.4),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}