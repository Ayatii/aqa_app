// import 'package:aqa_app/App_Colors.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_auth/firebase_auth.dart';

// class SplashScreen extends StatelessWidget {
//   const SplashScreen({super.key});

//   @override
//   Widget build(BuildContext context) {
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       await Future.delayed(const Duration(seconds: 5));
//       User? user = FirebaseAuth.instance.currentUser;
//       Navigator.pushReplacementNamed(
//         context,
//         user == null ? '/login' : '/dashboard_page',
//       );
//     });

//     return Scaffold(
//       backgroundColor: AppColors.primaryColor,
//       body: Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             const Icon(Icons.pool, size: 80, color: Colors.white),
//             const SizedBox(height: 20),
//             const Text(
//               'AQA SPORTS',
//               style: TextStyle(
//                 fontSize: 24,
//                 fontWeight: FontWeight.bold,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(height: 10),
//             const Text(
//               '',
//               style: TextStyle(fontSize: 18, color: Colors.white),
//             ),
//             const SizedBox(height: 10),
//             const Text(
//               'A',
//               style: TextStyle(
//                 fontSize: 16,
//                 fontStyle: FontStyle.italic,
//                 color: Colors.white70,
//               ),
//             ),
//             const SizedBox(height: 20),
//             const CircularProgressIndicator(
//               valueColor: AlwaysStoppedAnimation(Colors.white),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }



import 'package:aqa_app/App_Colors.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'dart:math';
import 'dart:async';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  
  final List<FloatingLogo> _logos = [];
  Timer? _spawnTimer;
  final Random _random = Random();
  bool _isInitialized = false;
  int _uniqueIdCounter = 0; // Compteur pour garantir l'unicité
  
  // Configuration
  static const List<double> sizes = [40, 60, 80, 100, 120, 140];
  static const double minOpacity = 0.15;
  static const double maxOpacity = 0.7;
  static const int minDurationSeconds = 8;
  static const int maxDurationSeconds = 16;
  static const int lanesCount = 12;
  
  final List<double> _laneLastY = List.filled(12, -9999);
  
  @override
  void initState() {
    super.initState();
    
    // Navigation après 5 secondes
    Timer(const Duration(seconds: 5), _navigateToNext);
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
    _prefillLogos(200);
    _startContinuousSpawning();
  }
  
  void _navigateToNext() async {
    if (!mounted) return;
    
    User? user = FirebaseAuth.instance.currentUser;
    Navigator.pushReplacementNamed(
      context,
      user == null ? '/login' : '/dashboard_page',
    );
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
      
      final burstCount = 2 + _random.nextInt(3);
      for (int i = 0; i < burstCount; i++) {
        _spawnLogo();
      }
      
      final delay = 120 + _random.nextInt(80);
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
    
    // Système de lanes pour éviter chevauchements
    final lane = _random.nextInt(lanesCount);
    final laneWidth = screenSize.width / lanesCount;
    final left = laneWidth * lane + (laneWidth - size) / 2;
    
    final nowY = screenSize.height - yOffset;
    if (nowY - _laneLastY[lane] < size * 1.2) {
      return;
    }
    _laneLastY[lane] = nowY;
    
    final duration = (minDurationSeconds + 
        _random.nextInt(maxDurationSeconds - minDurationSeconds)).toDouble();
    
    final startY = screenSize.height - yOffset;
    final endY = -size - 50;
    
    // ID unique garanti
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
      
      Timer(Duration(seconds: duration.toInt() + 1), () {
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
    _spawnTimer?.cancel();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          // Logos animés en arrière-plan
          if (_isInitialized) 
            ..._logos.map((logo) => AnimatedLogoWidget(
              key: ValueKey('logo_${logo.id}'), // Clé plus robuste
              logo: logo,
            )).toList(),
          
          // Overlays d'effet
          _buildOverlays(),
          
          // Contenu principal
          _buildCenterContent(),
        ],
      ),
    );
  }
  
  Widget _buildOverlays() {
    return Stack(
      children: [
        // Vignette extérieure
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 1.0,
              colors: [
                Colors.transparent,
                Colors.black.withOpacity(0.1),
                Colors.black.withOpacity(0.4),
                Colors.black.withOpacity(0.7),
              ],
              stops: const [0.0, 0.4, 0.7, 1.0],
            ),
          ),
        ),
        
        // Fade haut et bas
        Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black,
                Colors.transparent,
                Colors.transparent,
                Colors.black,
              ],
              stops: [0.0, 0.3, 0.7, 1.0],
            ),
          ),
        ),
        
        // Spot central sombre pour faire ressortir le contenu
        Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.center,
              radius: 0.5,
              colors: [
                Colors.black.withOpacity(0.8),
                Colors.black.withOpacity(0.5),
                Colors.black.withOpacity(0.2),
                Colors.transparent,
              ],
              stops: const [0.0, 0.3, 0.6, 1.0],
            ),
          ),
        ),
      ],
    );
  }
  
  Widget _buildCenterContent() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo principal avec effet glow
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.6),
                  blurRadius: 50,
                  spreadRadius: 10,
                ),
                BoxShadow(
                  color: AppColors.primaryColor.withOpacity(0.3),
                  blurRadius: 100,
                  spreadRadius: 20,
                ),
              ],
            ),
            child: _buildMainLogo(),
          ),
          
          const SizedBox(height: 40),
          
          // Titre avec effet brillant
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [
                AppColors.primaryColor,
                Colors.white,
                AppColors.primaryColor,
              ],
            ).createShader(bounds),
            child: const Text(
              'AQA SPORTS',
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 4,
              ),
            ),
          ),
          
          const SizedBox(height: 15),
          
          const Text(
            'From Zero to Hero',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
              fontStyle: FontStyle.italic,
              letterSpacing: 2,
            ),
          ),
          
          const SizedBox(height: 60),
          
          // Indicateur de chargement avec couleur de l'app
          SizedBox(
            width: 50,
            height: 50,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation(AppColors.primaryColor),
              backgroundColor: AppColors.primaryColor.withOpacity(0.2),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildMainLogo() {
    return Image.asset(
      'assets/a.png',
      width: 120,
      height: 120,
      fit: BoxFit.contain,
      errorBuilder: (context, error, stackTrace) {
        return Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.black,
            border: Border.all(color: AppColors.primaryColor, width: 2),
          ),
          child: Center(
            child: Text(
              'A',
              style: TextStyle(
                fontSize: 60,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryColor,
              ),
            ),
          ),
        );
      },
    );
  }
}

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
              child: _buildFloatingLogo(),
            ),
          ),
        );
      },
    );
  }
  
  Widget _buildFloatingLogo() {
    return Image.asset(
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
              color: AppColors.primaryColor.withOpacity(0.8), 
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
                color: AppColors.primaryColor.withOpacity(0.8),
              ),
            ),
          ),
        );
      },
    );
  }
}