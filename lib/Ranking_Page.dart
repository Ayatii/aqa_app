import 'package:aqa_app/App_Colors.dart';
import 'package:aqa_app/Database_Service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RankingPage extends StatefulWidget {
  const RankingPage({super.key});

  @override
  _RankingPageState createState() => _RankingPageState();
}

class _RankingPageState extends State<RankingPage> with TickerProviderStateMixin {
  final DbService _dbService = DbService();
  List<Map<String, dynamic>> _rankings = [];
  List<Map<String, dynamic>> _filteredRankings = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  bool _hasMore = true;
  DocumentSnapshot? _lastDocument;
  TextEditingController _searchController = TextEditingController();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late AnimationController _celebrationController;
  late Animation<double> _rotationAnimation;

  final ScrollController _scrollController = ScrollController();
  bool _showTopButton = false;
  String _sortBy = 'totalScore'; // Default sorting by score

  // Couleurs des médailles pour le top 3
  final List<Color> _medalColors = [
    Color.fromARGB(255, 196, 178, 81), // Gold
    Color.fromARGB(255, 48, 45, 45), // Silver
    Color(0xFFCD7F32), // Bronze
  ];

  @override
  void initState() {
    super.initState();
    _setupAnimations();
    _loadRankings();
    _searchController.addListener(_filterRankings);

    _scrollController.addListener(() {
      setState(() {
        _showTopButton = _scrollController.offset > 200;
      });

      if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 50 &&
          !_isLoadingMore &&
          _hasMore) {
        _loadMoreRankings();
      }
    });

    _animationController.forward();
  }

  void _setupAnimations() {
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
    _celebrationController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat(reverse: true);
    _rotationAnimation = Tween<double>(begin: 0.0, end: 0.2).animate(
      CurvedAnimation(parent: _celebrationController, curve: Curves.easeInOut),
    );
  }

  Future<void> _loadRankings() async {
    try {
      setState(() {
        _isLoading = true;
        _rankings.clear();
        _filteredRankings.clear();
        _lastDocument = null;
        _hasMore = true;
      });

      final adherents = await _dbService.getAllAdherentsPaginated(limit: 20, startAfter: null);

      if (adherents.isEmpty) {
        setState(() {
          _hasMore = false;
          _isLoading = false;
        });
        return;
      }

      _lastDocument = adherents.isNotEmpty
          ? await FirebaseFirestore.instance.collection('adherents').doc(adherents.last['id']).get()
          : null;

      List<Map<String, dynamic>> rankings = adherents.map((adherent) {
        return {
          'adherentId': adherent['id'],
          'nom': adherent['nom'] ?? 'Inconnu',
          'prenom': adherent['prenom'] ?? 'Inconnu',
          'matricule': adherent['matricule'] ?? 'N/A',
          'telephone': adherent['telephone'] ?? 'N/A',
          'totalScore': adherent['totalScore'] ?? 0,
          'totalDistance': adherent['totalDistance'] ?? 0,
        };
      }).toList();

      rankings.sort((a, b) {
        if (_sortBy == 'totalScore') {
          return (b['totalScore'] as int).compareTo(a['totalScore'] as int);
        } else {
          return (b['totalDistance'] as int).compareTo(a['totalDistance'] as int);
        }
      });

      setState(() {
        _rankings = rankings;
        _filteredRankings = rankings;
        _isLoading = false;
      });
      _animationController.forward(from: 0);
    } catch (e) {
      print('Erreur dans _loadRankings: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement du classement : $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadMoreRankings() async {
    if (!_hasMore || _isLoadingMore) return;

    try {
      setState(() {
        _isLoadingMore = true;
      });

      final adherents = await _dbService.getAllAdherentsPaginated(
        limit: 20,
        startAfter: _lastDocument,
      );

      if (adherents.isEmpty) {
        setState(() {
          _hasMore = false;
          _isLoadingMore = false;
        });
        return;
      }

      _lastDocument = adherents.isNotEmpty
          ? await FirebaseFirestore.instance.collection('adherents').doc(adherents.last['id']).get()
          : null;

      List<Map<String, dynamic>> newRankings = adherents.map((adherent) {
        return {
          'adherentId': adherent['id'],
          'nom': adherent['nom'] ?? 'Inconnu',
          'prenom': adherent['prenom'] ?? 'Inconnu',
          'matricule': adherent['matricule'] ?? 'N/A',
          'telephone': adherent['telephone'] ?? 'N/A',
          'totalScore': adherent['totalScore'] ?? 0,
          'totalDistance': adherent['totalDistance'] ?? 0,
        };
      }).toList();

      setState(() {
        _rankings.addAll(newRankings);
        _filterRankings();
        _isLoadingMore = false;
      });
      _animationController.forward(from: 0);
    } catch (e) {
      print('Erreur dans _loadMoreRankings: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors du chargement des données supplémentaires : $e'),
            backgroundColor: Colors.redAccent,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  void _filterRankings() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _filteredRankings = _rankings.where((ranking) {
        final nom = ranking['nom'].toString().toLowerCase();
        final prenom = ranking['prenom'].toString().toLowerCase();
        final matricule = ranking['matricule'].toString().toLowerCase();
        final telephone = ranking['telephone'].toString().toLowerCase();
        final nomPrenom = '$nom $prenom';
        final prenomNom = '$prenom $nom';

        return nom.contains(query) ||
            prenom.contains(query) ||
            nomPrenom.contains(query) ||
            prenomNom.contains(query) ||
            matricule.contains(query) ||
            telephone.contains(query);
      }).toList();

      _filteredRankings.sort((a, b) {
        if (_sortBy == 'totalScore') {
          return (b['totalScore'] as int).compareTo(a['totalScore'] as int);
        } else {
          return (b['totalDistance'] as int).compareTo(a['totalDistance'] as int);
        }
      });
    });
    _animationController.forward(from: 0);
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    _celebrationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            pinned: true,
            floating: true,
            backgroundColor: AppColors.primaryColor,
            title: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                SizedBox(width: 8),
                Text(
                  'Classement',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppColors.white,
                  ),
                ),
              ],
            ),
            centerTitle: true,
            elevation: 4,
            actions: [
              Container(
                margin: EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  color: AppColors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: IconButton(
                  icon: const Icon(Icons.refresh, color: AppColors.white, size: 22),
                  onPressed: () {
                    HapticFeedback.mediumImpact();
                    _loadRankings();
                  },
                  tooltip: 'Rafraîchir',
                ),
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Hero(
                tag: 'searchBar',
                child: Container(
                  height: 50,
                  decoration: BoxDecoration(
                    color: AppColors.lightBackgroundColor,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.neutralColor.withOpacity(0.1),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Rechercher un champion...',
                      hintStyle: GoogleFonts.poppins(
                        fontSize: 11,
                        color: AppColors.secondaryTextColor.withOpacity(0.6),
                      ),
                      prefixIcon: Icon(Icons.search, color: AppColors.accentColor, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: Container(
                                padding: EdgeInsets.all(2),
                                decoration: BoxDecoration(
                                  color: AppColors.neutralColor.withOpacity(0.1),
                                  shape: BoxShape.circle,
                                ),
                                child: Icon(Icons.close, color: AppColors.secondaryTextColor, size: 16),
                              ),
                              onPressed: () {
                                HapticFeedback.lightImpact();
                                setState(() {
                                  _searchController.clear();
                                  _filterRankings();
                                });
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                      fillColor: AppColors.lightBackgroundColor,
                      filled: true,
                    ),
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      color: AppColors.textColor,
                    ),
                    onChanged: (_) => _filterRankings(),
                    textInputAction: TextInputAction.search,
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _filteredRankings.isEmpty
                        ? 'Aucun résultat'
                        : '${_filteredRankings.length} nageurs',
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.secondaryTextColor,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      showMenu(
                        context: context,
                        position: RelativeRect.fromLTRB(100, 100, 0, 0),
                        items: [
                          PopupMenuItem(
                            value: 'totalScore',
                            child: Text(
                              'Classement par score',
                              style: GoogleFonts.poppins(
                                fontSize: 9,
                                fontWeight: FontWeight.w500,
                                color: AppColors.accentColor,
                              ),
                            ),
                          ),
                          PopupMenuItem(
                            value: 'totalDistance',
                            child: Text(
                              'Classement par distance',
                              style: GoogleFonts.poppins(
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                                color: AppColors.accentColor,
                              ),
                            ),
                          ),
                        ],
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ).then((value) {
                        if (value != null) {
                          setState(() {
                            _sortBy = value;
                            _filterRankings();
                          });
                        }
                      });
                    },
                    child: Row(
                      children: [
                        Text(
                          _sortBy == 'totalScore' ? 'Classement par score' : 'Classement par distance',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w500,
                            color: AppColors.accentColor,
                          ),
                        ),
                        Icon(
                          Icons.arrow_drop_down,
                          color: AppColors.accentColor,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) {
                if (_isLoading && _rankings.isEmpty) {
                  return _buildShimmerEffect();
                }
                if (index == _filteredRankings.length && _hasMore) {
                  return Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.accentColor,
                      ),
                    ),
                  );
                }
                if (index >= _filteredRankings.length) return SizedBox.shrink();
                final ranking = _filteredRankings[index];
                return FadeTransition(
                  opacity: _fadeAnimation,
                  child: _buildRankingCard(context, ranking, index + 1),
                );
              },
              childCount: _filteredRankings.length + (_hasMore ? 1 : 0),
            ),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: 16), // Padding at the bottom
          ),
        ],
      ),
      floatingActionButton: _showTopButton
          ? FloatingActionButton.small(
              onPressed: _scrollToTop,
              backgroundColor: AppColors.accentColor,
              foregroundColor: Colors.white,
              elevation: 4,
              heroTag: null,
              tooltip: 'Retour en haut',
              child: const Icon(Icons.arrow_upward, size: 20),
            )
          : null,
    );
  }

  Widget _buildShimmerEffect() {
    return ListView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: 5,
      itemBuilder: (context, index) {
        final isTop3 = index < 3;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 16),
          child: Container(
            height: 120,
            decoration: BoxDecoration(
              color: AppColors.lightBackgroundColor,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                SizedBox(width: 16),
                _buildShimmerCircle(isTop3 ? 44 : 38),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildShimmerRectangle(120, 14),
                      SizedBox(height: 8),
                      _buildShimmerRectangle(80, 10),
                      SizedBox(height: 8),
                      _buildShimmerRectangle(60, 10),
                      SizedBox(height: 8),
                      _buildShimmerRectangle(100, 10),
                    ],
                  ),
                ),
                _buildShimmerRectangle(20, 14, radius: 4),
                SizedBox(width: 16),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildShimmerCircle(double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey.shade300,
            Colors.grey.shade100,
            Colors.grey.shade300,
          ],
        ),
      ),
    );
  }

  Widget _buildShimmerRectangle(double width, double height, {double radius = 8}) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.grey.shade300,
            Colors.grey.shade100,
            Colors.grey.shade300,
          ],
        ),
      ),
    );
  }

  Widget _buildRankingCard(BuildContext context, Map<String, dynamic> ranking, int rank) {
    final isTopThree = rank <= 3;
    final cardHeight = 120.0;

    Color rankColor = AppColors.accentColor;
    if (isTopThree) {
      rankColor = _medalColors[rank - 1];
    }

    // Convert distance from meters to kilometers without rounding
    double distanceInKm = ranking['totalDistance'] / 1000;
    String distanceText = 'Distance: ${ranking['totalDistance']}m (${distanceInKm}Km)';

    return GestureDetector(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 2, horizontal: 16),
        child: Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
            side: BorderSide(
              color: isTopThree ? rankColor.withOpacity(0.5) : AppColors.neutralColor.withOpacity(0.2),
              width: isTopThree ? 1.5 : 1,
            ),
          ),
          child: Container(
            height: cardHeight,
            decoration: BoxDecoration(
              color: AppColors.lightBackgroundColor.withOpacity(0.9),
              borderRadius: BorderRadius.circular(20),
            ),
            padding: const EdgeInsets.all(12),
            child: Stack(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    _buildRankBadge(rank, rankColor, isTopThree),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Row(
                            children: [
                              Flexible(
                                child: Text(
                                  '${ranking['nom']} ${ranking['prenom']}',
                                  style: GoogleFonts.poppins(
                                    fontSize: isTopThree ? 12 : 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.badge, color: AppColors.secondaryTextColor, size: 14),
                              SizedBox(width: 4),
                              Flexible(
                                child: Text(
                                  'Matricule: ${ranking['matricule']}',
                                  style: GoogleFonts.poppins(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w400,
                                    color: AppColors.secondaryTextColor,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.score, color: rankColor, size: 14),
                              SizedBox(width: 4),
                              Text(
                                'Score: ${ranking['totalScore']}',
                                style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w500,
                                  color: rankColor,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 4),
                          Row(
                            children: [
                              Icon(Icons.pool, color: rankColor, size: 14),
                              SizedBox(width: 4),
                              Text(
                                distanceText,
                                style: GoogleFonts.poppins(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w400,
                                  color: rankColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios,
                      color: rankColor,
                      size: 16,
                    ),
                  ],
                ),
                if (isTopThree)
                  Positioned(
                    top: 8,
                    right: 16,
                    child: _buildWinnerBadge(rank, rankColor),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRankBadge(int rank, Color color, bool isTopThree) {
    IconData? rankIcon;
    if (rank == 1) rankIcon = Icons.looks_one;
    else if (rank == 2) rankIcon = Icons.looks_two;
    else if (rank == 3) rankIcon = Icons.looks_3;

    return Container(
      width: isTopThree ? 44 : 38,
      height: isTopThree ? 44 : 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withOpacity(isTopThree ? 0.2 : 0.1),
        border: Border.all(
          color: color.withOpacity(0.5),
          width: 1.5,
        ),
      ),
      child: Center(
        child: isTopThree && rankIcon != null
            ? Icon(
                rankIcon,
                color: color,
                size: 22,
              )
            : Text(
                rank.toString(),
                style: GoogleFonts.poppins(
                  fontSize: isTopThree ? 14 : 13,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
      ),
    );
  }

  Widget _buildWinnerBadge(int rank, Color color) {
    String text = '';
    IconData icon = Icons.celebration;

    switch (rank) {
      case 1:
        text = '🏆';
        break;
      case 2:
        text = '🥈';
        break;
      case 3:
        text = '🥉';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            text,
            style: GoogleFonts.poppins(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          SizedBox(width: 4),
          RotationTransition(
            turns: _rotationAnimation,
            child: Icon(
              icon,
              color: color,
              size: 14,
            ),
          ),
        ],
      ),
    );
  }
}


// Classe complémentaire pour les couleurs et styles de l'application
// class AppColors {
//   static const Color backgroundColor = Color(0xFFF8F9FC);
//   static const Color lightBackgroundColor = Colors.white;
//   static const Color textColor = Color(0xFF2D3142);
//   static const Color secondaryTextColor = Color(0xFF7B8794);
//   static const Color accentColor = Color(0xFF2A93D5);
//   static const Color primaryColor = Color(0xFF0062CC);
//   static const Color secondaryColor = Color(0xFF48CAE4);
//   static const Color tertiaryColor = Color(0xFF00B4D8);
//   static const Color neutralColor = Color(0xFFDCE0E6);
//   static const Color white = Colors.white;

//   static const LinearGradient primaryGradient = LinearGradient(
//     colors: [primaryColor, tertiaryColor],
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//   );

//   static const LinearGradient accentGradient = LinearGradient(
//     colors: [accentColor, secondaryColor],
//     begin: Alignment.topLeft,
//     end: Alignment.bottomRight,
//   );
// }







// import 'package:aqa_app/App_Colors.dart';
// import 'package:aqa_app/Database_Service.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'package:cached_network_image/cached_network_image.dart';

// class RankingPage extends StatefulWidget {
//   const RankingPage({super.key});

//   @override
//   _RankingPageState createState() => _RankingPageState();
// }

// class _RankingPageState extends State<RankingPage> with TickerProviderStateMixin {
//   final DbService _dbService = DbService();
//   List<Map<String, dynamic>> _rankings = [];
//   List<Map<String, dynamic>> _filteredRankings = [];
//   bool _isLoading = false;
//   bool _isLoadingMore = false;
//   bool _hasMore = true;
//   DocumentSnapshot? _lastDocument;
//   TextEditingController _searchController = TextEditingController();
//   late AnimationController _animationController;
//   late Animation<double> _fadeAnimation;
//   late AnimationController _celebrationController;
//   late Animation<double> _scaleAnimation;

//   final ScrollController _scrollController = ScrollController();
//   bool _showTopButton = false;
//   String _sortBy = 'totalScore'; // Default sorting by score

//   // Couleurs des médailles avec gradients
//   final List<LinearGradient> _medalGradients = [
//     LinearGradient(colors: [Color(0xFFFFD700), Color(0xFFDAA520)]), // Gold
//     LinearGradient(colors: [Color(0xFFC0C0C0), Color(0xFFA9A9A9)]), // Silver
//     LinearGradient(colors: [Color(0xFFCD7F32), Color(0xFFB87333)]), // Bronze
//   ];

//   @override
//   void initState() {
//     super.initState();
//     _setupAnimations();
//     _loadRankings();
//     _searchController.addListener(_filterRankings);

//     _scrollController.addListener(() {
//       setState(() {
//         _showTopButton = _scrollController.offset > 200;
//       });

//       if (_scrollController.position.pixels >=
//               _scrollController.position.maxScrollExtent - 50 &&
//           !_isLoadingMore &&
//           _hasMore) {
//         _loadMoreRankings();
//       }
//     });
//   }

//   void _setupAnimations() {
//     _animationController = AnimationController(
//       duration: const Duration(milliseconds: 800),
//       vsync: this,
//     );
//     _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
//       CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
//     );
//     _celebrationController = AnimationController(
//       duration: const Duration(milliseconds: 1500),
//       vsync: this,
//     )..repeat(reverse: true);
//     _scaleAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
//       CurvedAnimation(parent: _celebrationController, curve: Curves.easeInOut),
//     );
//     _animationController.forward();
//   }

//   Future<void> _loadRankings() async {
//     try {
//       setState(() {
//         _isLoading = true;
//         _rankings.clear();
//         _filteredRankings.clear();
//         _lastDocument = null;
//         _hasMore = true;
//       });

//       final adherents = await _dbService.getAllAdherentsPaginated(limit: 20, startAfter: null);

//       if (adherents.isEmpty) {
//         setState(() {
//           _hasMore = false;
//           _isLoading = false;
//         });
//         return;
//       }

//       _lastDocument = adherents.isNotEmpty
//           ? await FirebaseFirestore.instance.collection('adherents').doc(adherents.last['id']).get()
//           : null;

//       List<Map<String, dynamic>> rankings = adherents.map((adherent) {
//         return {
//           'adherentId': adherent['id'],
//           'nom': adherent['nom'] ?? 'Inconnu',
//           'prenom': adherent['prenom'] ?? 'Inconnu',
//           'matricule': adherent['matricule'] ?? 'N/A',
//           'telephone': adherent['telephone'] ?? 'N/A',
//           'totalScore': adherent['totalScore']?.toInt() ?? 0,
//           'totalDistance': adherent['totalDistance']?.toInt() ?? 0,
//           'avatarUrl': adherent['avatarUrl'], // Ajout d'un champ pour l'image de profil
//         };
//       }).toList();

//       rankings.sort((a, b) => _sortRankings(a, b));

//       setState(() {
//         _rankings = rankings;
//         _filteredRankings = rankings;
//         _isLoading = false;
//       });
//       _animationController.forward(from: 0);
//     } catch (e) {
//       print('Erreur dans _loadRankings: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement du classement : $e'),
//             backgroundColor: Colors.redAccent,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//           ),
//         );
//       }
//       setState(() {
//         _isLoading = false;
//       });
//     }
//   }

//   Future<void> _loadMoreRankings() async {
//     if (!_hasMore || _isLoadingMore) return;

//     try {
//       setState(() {
//         _isLoadingMore = true;
//       });

//       final adherents = await _dbService.getAllAdherentsPaginated(
//         limit: 20,
//         startAfter: _lastDocument,
//       );

//       if (adherents.isEmpty) {
//         setState(() {
//           _hasMore = false;
//           _isLoadingMore = false;
//         });
//         return;
//       }

//       _lastDocument = adherents.isNotEmpty
//           ? await FirebaseFirestore.instance.collection('adherents').doc(adherents.last['id']).get()
//           : null;

//       List<Map<String, dynamic>> newRankings = adherents.map((adherent) {
//         return {
//           'adherentId': adherent['id'],
//           'nom': adherent['nom'] ?? 'Inconnu',
//           'prenom': adherent['prenom'] ?? 'Inconnu',
//           'matricule': adherent['matricule'] ?? 'N/A',
//           'telephone': adherent['telephone'] ?? 'N/A',
//           'totalScore': adherent['totalScore']?.toInt() ?? 0,
//           'totalDistance': adherent['totalDistance']?.toInt() ?? 0,
//         };
//       }).toList();

//       setState(() {
//         _rankings.addAll(newRankings);
//         _filterRankings();
//         _isLoadingMore = false;
//       });
//       _animationController.forward(from: 0);
//     } catch (e) {
//       print('Erreur dans _loadMoreRankings: $e');
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           SnackBar(
//             content: Text('Erreur lors du chargement des données supplémentaires : $e'),
//             backgroundColor: Colors.redAccent,
//             behavior: SnackBarBehavior.floating,
//             shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
//           ),
//         );
//       }
//       setState(() {
//         _isLoadingMore = false;
//       });
//     }
//   }

//   int _sortRankings(Map<String, dynamic> a, Map<String, dynamic> b) {
//     if (_sortBy == 'totalScore') {
//       return (b['totalScore'] as int).compareTo(a['totalScore'] as int);
//     } else {
//       return (b['totalDistance'] as int).compareTo(a['totalDistance'] as int);
//     }
//   }

//   void _filterRankings() {
//     final query = _searchController.text.toLowerCase().trim();

//     setState(() {
//       _filteredRankings = _rankings.where((ranking) {
//         final nom = ranking['nom'].toString().toLowerCase();
//         final prenom = ranking['prenom'].toString().toLowerCase();
//         final matricule = ranking['matricule'].toString().toLowerCase();
//         final telephone = ranking['telephone'].toString().toLowerCase();
//         final nomPrenom = '$nom $prenom';
//         final prenomNom = '$prenom $nom';

//         return nom.contains(query) ||
//             prenom.contains(query) ||
//             nomPrenom.contains(query) ||
//             prenomNom.contains(query) ||
//             matricule.contains(query) ||
//             telephone.contains(query);
//       }).toList();

//       _filteredRankings.sort(_sortRankings);
//     });
//     _animationController.forward(from: 0);
//   }

//   void _scrollToTop() {
//     _scrollController.animateTo(
//       0,
//       duration: Duration(milliseconds: 500),
//       curve: Curves.easeInOut,
//     );
//   }

//   @override
//   void dispose() {
//     _searchController.dispose();
//     _animationController.dispose();
//     _celebrationController.dispose();
//     _scrollController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.backgroundColor,
//       appBar: _buildAppBar(),
//       body: Column(
//         children: [
//           _buildSearchBar(),
//           _buildRankingsHeader(),
//           Expanded(
//             child: AnimatedSwitcher(
//               duration: const Duration(milliseconds: 600),
//               transitionBuilder: (child, animation) => FadeTransition(opacity: animation, child: child),
//               child: _isLoading && _rankings.isEmpty
//                   ? _buildShimmerEffect()
//                   : _buildRankingsList(),
//             ),
//           ),
//         ],
//       ),
//       floatingActionButton: _showTopButton ? _buildScrollToTopButton() : null,
//     );
//   }

//   PreferredSizeWidget _buildAppBar() {
//     return AppBar(
//       backgroundColor: AppColors.primaryColor,
//       title: Row(
//         mainAxisAlignment: MainAxisAlignment.start,
//         children: [
//           Icon(Icons.emoji_events, color: Colors.amber, size: 24),
//           SizedBox(width: 8),
//           Text(
//             'Classements',
//             style: GoogleFonts.poppins(
//               fontSize: 18,

//               fontWeight: FontWeight.w700,
//               color: AppColors.white,
//             ),
//           ),
//         ],
//       ),
//       centerTitle: false,
//       elevation: 4,
//       actions: [
//         Container(
//           margin: EdgeInsets.only(right: 8),
//           decoration: BoxDecoration(
//             color: AppColors.white.withOpacity(0.2),
//             borderRadius: BorderRadius.circular(8),
//           ),
//           child: IconButton(
//             icon: const Icon(Icons.refresh, color: AppColors.white, size: 22),
//             onPressed: () {
//               HapticFeedback.mediumImpact();
//               _loadRankings();
//             },
//             tooltip: 'Rafraîchir',
//           ),
//         ),
//       ],
//     );
//   }

//   Widget _buildSearchBar() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
//       child: Hero(
//         tag: 'searchBar',
//         child: Container(
//           height: 50,
//           decoration: BoxDecoration(
//             color: AppColors.lightBackgroundColor,
//             borderRadius: BorderRadius.circular(16),
//             boxShadow: [
//               BoxShadow(
//                 color: AppColors.neutralColor.withOpacity(0.1),
//                 blurRadius: 10,
//                 offset: const Offset(0, 4),
//               ),
//             ],
//           ),
//           child: TextField(
//             controller: _searchController,
//             decoration: InputDecoration(
//               hintText: 'Rechercher un champion...',
//               hintStyle: GoogleFonts.poppins(
//                 fontSize: 14,
//                 color: AppColors.secondaryTextColor.withOpacity(0.6),
//               ),
//               prefixIcon: Icon(Icons.search, color: AppColors.accentColor, size: 20),
//               suffixIcon: _searchController.text.isNotEmpty
//                   ? IconButton(
//                       icon: Container(
//                         padding: EdgeInsets.all(2),
//                         decoration: BoxDecoration(
//                           color: AppColors.neutralColor.withOpacity(0.1),
//                           shape: BoxShape.circle,
//                         ),
//                         child: Icon(Icons.close, color: AppColors.secondaryTextColor, size: 16),
//                       ),
//                       onPressed: () {
//                         HapticFeedback.lightImpact();
//                         setState(() {
//                           _searchController.clear();
//                           _filterRankings();
//                         });
//                       },
//                     )
//                   : null,
//               border: OutlineInputBorder(
//                 borderRadius: BorderRadius.circular(16),
//                 borderSide: BorderSide.none,
//               ),
//               contentPadding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
//               fillColor: AppColors.lightBackgroundColor,
//               filled: true,
//             ),
//             style: GoogleFonts.poppins(
//               fontSize: 14,
//               color: AppColors.textColor,
//             ),
//             onChanged: (_) => _filterRankings(),
//             textInputAction: TextInputAction.search,
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildRankingsHeader() {
//     return Padding(
//       padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           Text(
//             _filteredRankings.isEmpty
//                 ? 'Aucun résultat'
//                 : '${_filteredRankings.length} nageurs',
//             style: GoogleFonts.poppins(
//               fontSize: 14,
//               fontWeight: FontWeight.w500,
//               color: AppColors.secondaryTextColor,
//             ),
//           ),
//           GestureDetector(
//             onTap: () {
//               showMenu(
//                 context: context,
//                 position: RelativeRect.fromLTRB(100, 100, 0, 0),
//                 items: [
//                   PopupMenuItem(
//                     value: 'totalScore',
//                     child: Text(
//                       'Classement par score',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                         color: AppColors.accentColor,
//                       ),
//                     ),
//                   ),
//                   PopupMenuItem(
//                     value: 'totalDistance',
//                     child: Text(
//                       'Classement par distance',
//                       style: GoogleFonts.poppins(
//                         fontSize: 12,
//                         fontWeight: FontWeight.w500,
//                         color: AppColors.accentColor,
//                       ),
//                     ),
//                   ),
//                 ],
//                 elevation: 8,
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ).then((value) {
//                 if (value != null) {
//                   setState(() {
//                     _sortBy = value;
//                     _filterRankings();
//                   });
//                 }
//               });
//             },
//             child: Row(
//               children: [
//                 Text(
//                   _sortBy == 'totalScore' ? 'Par Score' : 'Par Distance',
//                   style: GoogleFonts.poppins(
//                     fontSize: 12,
//                     fontWeight: FontWeight.w500,
//                     color: AppColors.accentColor,
//                   ),
//                 ),
//                 Icon(
//                   Icons.arrow_drop_down,
//                   color: AppColors.accentColor,
//                   size: 20,
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildRankingsList() {
//     if (_filteredRankings.isEmpty && !_isLoading) {
//       return Center(
//         child: Column(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Icon(
//               Icons.sentiment_dissatisfied,
//               size: 40,
//               color: AppColors.secondaryTextColor.withOpacity(0.5),
//             ),
//             const SizedBox(height: 12),
//             Text(
//               'Aucun champion trouvé.',
//               style: GoogleFonts.poppins(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w500,
//                 color: AppColors.secondaryTextColor,
//               ),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               'Essayez avec un autre terme de recherche',
//               style: GoogleFonts.poppins(
//                 fontSize: 14,
//                 fontWeight: FontWeight.w400,
//                 color: AppColors.secondaryTextColor.withOpacity(0.7),
//               ),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 24),
//             ElevatedButton.icon(
//               onPressed: () {
//                 _searchController.clear();
//                 _filterRankings();
//               },
//               icon: Icon(Icons.refresh_outlined, size: 18),
//               label: Text('Réinitialiser'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: AppColors.accentColor,
//                 foregroundColor: Colors.white,
//                 padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//                 textStyle: GoogleFonts.poppins(
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500,
//                 ),
//                 shape: RoundedRectangleBorder(
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//               ),
//             ),
//           ],
//         ),
//       );
//     }

//     return RefreshIndicator(
//       onRefresh: _loadRankings,
//       color: AppColors.accentColor,
//       backgroundColor: AppColors.lightBackgroundColor,
//       strokeWidth: 2.5,
//       child: ListView.builder(
//         controller: _scrollController,
//         padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//         itemCount: _filteredRankings.length + (_hasMore ? 1 : 0),
//         physics: const AlwaysScrollableScrollPhysics(),
//         itemBuilder: (context, index) {
//           if (index == _filteredRankings.length && _hasMore) {
//             return Padding(
//               padding: const EdgeInsets.all(16.0),
//               child: Center(
//                 child: CircularProgressIndicator(
//                   color: AppColors.accentColor,
//                   valueColor: AlwaysStoppedAnimation<Color>(AppColors.accentColor),
//                 ),
//               ),
//             );
//           }

//           final ranking = _filteredRankings[index];
//           return FadeTransition(
//             opacity: _fadeAnimation,
//             child: _buildRankingCard(context, ranking, index + 1),
//           );
//         },
//       ),
//     );
//   }

//   Widget _buildShimmerEffect() {
//     return ListView.builder(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//       itemCount: 5,
//       itemBuilder: (context, index) {
//         final isTop3 = index < 3;

//         return Padding(
//           padding: const EdgeInsets.symmetric(vertical: 6),
//           child: Container(
//             height: isTop3 ? 120 : 90,
//             decoration: BoxDecoration(
//               color: AppColors.lightBackgroundColor,
//               borderRadius: BorderRadius.circular(20),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.05),
//                   blurRadius: 10,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Row(
//               children: [
//                 const SizedBox(width: 16),
//                 _buildShimmerCircle(isTop3 ? 48 : 40),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       _buildShimmerRectangle(120, 16),
//                       const SizedBox(height: 8),
//                       _buildShimmerRectangle(80, 12),
//                       const SizedBox(height: 8),
//                       _buildShimmerRectangle(60, 12),
//                       if (isTop3) ...[
//                         const SizedBox(height: 8),
//                         _buildShimmerRectangle(100, 12),
//                       ],
//                     ],
//                   ),
//                 ),
//                 _buildShimmerRectangle(20, 16, radius: 4),
//                 const SizedBox(width: 16),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildShimmerCircle(double size) {
//     return Container(
//       width: size,
//       height: size,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Colors.grey.shade300,
//             Colors.grey.shade100,
//             Colors.grey.shade300,
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildShimmerRectangle(double width, double height, {double radius = 8}) {
//     return Container(
//       width: width,
//       height: height,
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(radius),
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [
//             Colors.grey.shade300,
//             Colors.grey.shade100,
//             Colors.grey.shade300,
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildRankingCard(BuildContext context, Map<String, dynamic> ranking, int rank) {
//     final isTopThree = rank <= 3;
//     final cardHeight = isTopThree ? 120.0 : 90.0;

//     // Gradient pour le badge de rang
//     LinearGradient rankGradient = isTopThree
//         ? _medalGradients[rank - 1]
//         : LinearGradient(colors: [AppColors.accentColor, AppColors.accentColor.withOpacity(0.7)]);

//     return GestureDetector(
//       onTap: () {
//         HapticFeedback.selectionClick();
//         // Navigator.push(
//         //   context,
//         //   PageRouteBuilder(
//         //     pageBuilder: (context, animation, secondaryAnimation) =>
//         //         ProfileAdherentPage(adherentId: ranking['adherentId']),
//         //     transitionsBuilder: (context, animation, secondaryAnimation, child) {
//         //       const begin = Offset(0.0, 0.05);
//         //       const end = Offset.zero;
//         //       const curve = Curves.easeOutQuint;
//         //       var tween = Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
//         //       var offsetAnimation = animation.drive(tween);
//         //
//         //       return SlideTransition(
//         //         position: offsetAnimation,
//         //         child: FadeTransition(
//         //           opacity: animation,
//         //           child: child,
//         //         ),
//         //       );
//         //     },
//         //   ),
//         // );
//       },
//       child: Container(
//         margin: const EdgeInsets.symmetric(vertical: 6),
//         child: Card(
//           elevation: 0,
//           shape: RoundedRectangleBorder(
//             borderRadius: BorderRadius.circular(20),
//             side: BorderSide(
//               color: isTopThree ? _medalGradients[rank - 1].colors[0].withOpacity(0.5) : AppColors.neutralColor.withOpacity(0.2),
//               width: isTopThree ? 2 : 1,
//             ),
//           ),
//           child: Container(
//             height: cardHeight,
//             decoration: BoxDecoration(
//               gradient: isTopThree
//                   ? LinearGradient(
//                       colors: [
//                         AppColors.lightBackgroundColor,
//                         _medalGradients[rank - 1].colors[0].withOpacity(0.1),
//                       ],
//                       begin: Alignment.topLeft,
//                       end: Alignment.bottomRight,
//                     )
//                   : null,
//               color: isTopThree ? null : AppColors.lightBackgroundColor,
//               borderRadius: BorderRadius.circular(20),
//             ),
//             padding: const EdgeInsets.all(12),
//             child: Stack(
//               children: [
//                 Row(
//                   crossAxisAlignment: CrossAxisAlignment.center,
//                   children: [
//                     _buildRankBadge(rank, rankGradient, isTopThree, ranking['avatarUrl']),
//                     const SizedBox(width: 12),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisAlignment: MainAxisAlignment.center,
//                         children: [
//                           Row(
//                             children: [
//                               Flexible(
//                                 child: Text(
//                                   '${ranking['nom']} ${ranking['prenom']}',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: isTopThree ? 16 : 15,
//                                     fontWeight: FontWeight.w600,
//                                     color: AppColors.textColor,
//                                   ),
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 4),
//                           Row(
//                             children: [
//                               Icon(Icons.badge, color: AppColors.secondaryTextColor, size: 14),
//                               const SizedBox(width: 4),
//                               Flexible(
//                                 child: Text(
//                                   'Matricule: ${ranking['matricule']}',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 11,
//                                     fontWeight: FontWeight.w400,
//                                     color: AppColors.secondaryTextColor,
//                                   ),
//                                   overflow: TextOverflow.ellipsis,
//                                 ),
//                               ),
//                             ],
//                           ),
//                           const SizedBox(height: 4),
//                           Row(
//                             children: [
//                               Icon(Icons.score, color: rankGradient.colors[0], size: 14),
//                               const SizedBox(width: 4),
//                               Text(
//                                 'Score: ${ranking['totalScore']}',
//                                 style: GoogleFonts.poppins(
//                                   fontSize: 11,
//                                   fontWeight: FontWeight.w500,
//                                   color: rankGradient.colors[0],
//                                 ),
//                               ),
//                             ],
//                           ),
//                           if (isTopThree) ...[
//                             const SizedBox(height: 4),
//                             Row(
//                               children: [
//                                 Icon(Icons.pool, color: rankGradient.colors[0], size: 14),
//                                 const SizedBox(width: 4),
//                                 Text(
//                                   'Distance: ${ranking['totalDistance']} m',
//                                   style: GoogleFonts.poppins(
//                                     fontSize: 11,
//                                     fontWeight: FontWeight.w400,
//                                     color: rankGradient.colors[0],
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ],
//                       ),
//                     ),
//                     Icon(
//                       Icons.arrow_forward_ios,
//                       color: rankGradient.colors[0],
//                       size: isTopThree ? 16 : 14,
//                     ),
//                   ],
//                 ),
//                 if (isTopThree)
//                   Positioned(
//                     top: 8,
//                     right: 16,
//                     child: _buildWinnerBadge(rank, rankGradient),
//                   ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildRankBadge(int rank, LinearGradient gradient, bool isTopThree, String? avatarUrl) {
//     IconData? rankIcon;
//     if (rank == 1) rankIcon = Icons.looks_one;
//     else if (rank == 2) rankIcon = Icons.looks_two;
//     else if (rank == 3) rankIcon = Icons.looks_3;

//     return Container(
//       width: isTopThree ? 48 : 40,
//       height: isTopThree ? 48 : 40,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         gradient: gradient,
//         border: Border.all(
//           color: gradient.colors[0].withOpacity(0.5),
//           width: 2,
//         ),
//       ),
//       child: Center(
//         child: avatarUrl != null
//             ? ClipOval(
//                 child: CachedNetworkImage(
//                   imageUrl: avatarUrl,
//                   width: isTopThree ? 44 : 36,
//                   height: isTopThree ? 44 : 36,
//                   fit: BoxFit.cover,
//                   placeholder: (context, url) => CircularProgressIndicator(
//                     color: AppColors.accentColor,
//                     strokeWidth: 2,
//                   ),
//                   errorWidget: (context, url, error) => Icon(
//                     rankIcon ?? Icons.person,
//                     color: Colors.white,
//                     size: isTopThree ? 24 : 20,
//                   ),
//                 ),
//               )
//             : isTopThree && rankIcon != null
//                 ? Icon(
//                     rankIcon,
//                     color: Colors.white,
//                     size: 24,
//                   )
//                 : Text(
//                     rank.toString(),
//                     style: GoogleFonts.poppins(
//                       fontSize: isTopThree ? 16 : 15,
//                       fontWeight: FontWeight.w600,
//                       color: Colors.white,
//                     ),
//                   ),
//       ),
//     );
//   }

//   Widget _buildWinnerBadge(int rank, LinearGradient gradient) {
//     String emoji = '';
//     switch (rank) {
//       case 1:
//         emoji = '🏆';
//         break;
//       case 2:
//         emoji = '🥈';
//         break;
//       case 3:
//         emoji = '🥉';
//         break;
//     }

//     return ScaleTransition(
//       scale: _scaleAnimation,
//       child: Container(
//         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//         decoration: BoxDecoration(
//           gradient: gradient,
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: gradient.colors[0].withOpacity(0.3),
//               blurRadius: 6,
//               offset: Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Text(
//               emoji,
//               style: GoogleFonts.poppins(
//                 fontSize: 12,
//                 fontWeight: FontWeight.w600,
//                 color: Colors.white,
//               ),
//             ),
//             const SizedBox(width: 4),
//             Icon(
//               Icons.star,
//               color: Colors.white,
//               size: 14,
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildScrollToTopButton() {
//     return FloatingActionButton.small(
//       onPressed: _scrollToTop,
//       backgroundColor: AppColors.accentColor,
//       foregroundColor: Colors.white,
//       elevation: 4,
//       heroTag: null,
//       tooltip: 'Retour en haut',
//       child: const Icon(Icons.arrow_upward, size: 20),
//     );
//   }
// }