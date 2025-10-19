import 'dart:async';
import 'dart:math';
import 'package:aqa_app/Add_Adherent_Page.dart';
import 'package:aqa_app/Add_Subscription_Page.dart';
import 'package:aqa_app/Adherent_Profile_Page.dart';
import 'package:aqa_app/App_Colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'Database_Service.dart';

// Utility class for reusable widgets
class UIUtils {
  static Widget buildChip({
    required IconData icon,
    required String label,
    required Color color,
    required double fontSize,
    required double iconSize,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: iconSize, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: fontSize,
              fontWeight: FontWeight.w600,
              color: color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  static PopupMenuItem<String> buildPopupMenuItem({
    required String value,
    required IconData icon,
    required String label,
    required Color color,
    required double fontSize,
    required double iconSize,
  }) {
    return PopupMenuItem<String>(
      value: value,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: iconSize, color: color),
            ),
            const SizedBox(width: 8),
            Text(
              label,
              style: GoogleFonts.inter(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
                color: AppColors.textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AdherentsManagement extends StatefulWidget {
  const AdherentsManagement({super.key});

  @override
  _AdherentsManagementState createState() => _AdherentsManagementState();
}

class _AdherentsManagementState extends State<AdherentsManagement>
    with TickerProviderStateMixin {
  final DbService _databaseService = DbService();
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _adherents = [];
  List<Map<String, dynamic>> _filteredAdherents = [];
  Map<int, Map<String, dynamic>> _cache = {};
  bool _isLoading = false;
  bool _isFiltering = false;
  bool _hasMore = true;
  Timer? _debounce;
  Timer? _loadDebounce;
  late AnimationController _fadeController;
  late AnimationController _scaleController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;
  int _page = 1;
  final int _pageSize = 20;

  @override
  void initState() {
    super.initState();
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
    _scaleController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _fadeController, curve: Curves.easeOut),
    );
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutBack),
    );

    _loadAdherents();
    _searchController.addListener(_onSearchTextChanged);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _debounce?.cancel();
    _loadDebounce?.cancel();
    _fadeController.dispose();
    _scaleController.dispose();
    super.dispose();
  }

  Future<void> _loadAdherents({bool loadMore = false}) async {
    if (_isLoading || (!_hasMore && loadMore)) return;
    if (_loadDebounce?.isActive ?? false) _loadDebounce?.cancel();
    _loadDebounce = Timer(const Duration(milliseconds: 200), () async {
      setState(() => _isLoading = true);
      final pageToLoad = loadMore ? _page : 1;
      try {
        if (_cache.containsKey(pageToLoad)) {
          final cacheEntry = _cache[pageToLoad]!;
          final cacheTime = cacheEntry['timestamp'] as DateTime?;
          if (cacheTime != null && DateTime.now().difference(cacheTime).inMinutes < 5) {
            if (mounted) {
              setState(() {
                if (loadMore) {
                  _adherents.addAll(cacheEntry['data']);
                } else {
                  _adherents = List.from(cacheEntry['data']);
                }
                _filterAdherents();
                _isLoading = false;
                _hasMore = cacheEntry['data'].length == _pageSize;
                if (_hasMore && loadMore) _page++;
                print('Cache hit: page=$pageToLoad, adherents=${_adherents.length}, _hasMore=$_hasMore, _page=$_page');
              });
              if (!_isLoading) {
                _fadeController.forward();
                _scaleController.forward();
              }
            }
            return;
          }
        }

        final adherents = await _databaseService.getAllAdherents(
          page: pageToLoad,
          pageSize: _pageSize,
        );
        if (mounted) {
          setState(() {
            _cache[pageToLoad] = {
              'data': adherents,
              'timestamp': DateTime.now(),
            };
            if (loadMore) {
              _adherents.addAll(adherents);
            } else {
              _adherents = List.from(adherents);
              _cache.removeWhere((key, value) => key > 1);
              _cache[1] = {'data': List.from(adherents), 'timestamp': DateTime.now()};
            }
            _filterAdherents();
            _isLoading = false;
            _hasMore = adherents.length == _pageSize;
            if (_hasMore && loadMore) _page++;
            print('Fetched ${adherents.length} adherents for page $pageToLoad, _hasMore=$_hasMore, _page=$_page');
          });
          if (!_isLoading) {
            _fadeController.forward();
            _scaleController.forward();
          }

          if (_hasMore && adherents.isNotEmpty) {
            _preloadNextPage(pageToLoad + 1);
          }
        }
      } catch (e) {
        if (mounted) {
          setState(() => _isLoading = false);
          _showSnackBar('Erreur lors du chargement: $e', isError: true);
        }
      }
    });
  }

  Future<void> _preloadNextPage(int nextPage) async {
    if (_cache.containsKey(nextPage)) return;
    try {
      final adherents = await _databaseService.getAllAdherents(
        page: nextPage,
        pageSize: _pageSize,
      );
      if (mounted) {
        _cache[nextPage] = {
          'data': List.from(adherents),
          'timestamp': DateTime.now(),
        };
        print('Preloaded page $nextPage with ${adherents.length} adherents');
      }
    } catch (e) {
      print('Preload failed for page $nextPage: $e');
    }
  }

  void _filterAdherents() {
    setState(() => _isFiltering = true);
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      _filteredAdherents = List.from(_adherents);
    } else {
      _filteredAdherents = _adherents.where((adherent) {
        final nom = (adherent['nom'] as String?)?.toLowerCase() ?? '';
        final prenom = (adherent['prenom'] as String?)?.toLowerCase() ?? '';
        final matricule = (adherent['matricule'] as String?)?.toLowerCase() ?? '';
        final telephone = (adherent['telephone'] as String?)?.toLowerCase() ?? '';
        final email = (adherent['email'] as String?)?.toLowerCase() ?? '';
        return nom.contains(query) ||
            prenom.contains(query) ||
            '$nom $prenom'.contains(query) ||
            '$prenom $nom'.contains(query) ||
            matricule.contains(query) ||
            telephone.contains(query) ||
            email.contains(query);
      }).toList();
    }
    if (mounted) {
      setState(() => _isFiltering = false);
      print('Filtered: ${_filteredAdherents.length} adherents');
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.white,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            if (isError)
              TextButton(
                onPressed: () => _loadAdherents(),
                child: Text(
                  'Réessayer',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: Colors.white,
                  ),
                ),
              ),
          ],
        ),
        backgroundColor: isError ? AppColors.errorColor : AppColors.successColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: const EdgeInsets.all(12),
        elevation: 6,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _updateAdherent(String adherentId, Map<String, dynamic> updatedAdherent) async {
    try {
      await _databaseService.updateAdherent(adherentId, updatedAdherent);
      if (mounted) {
        setState(() {
          final index = _adherents.indexWhere((a) => a['id'] == adherentId);
          if (index != -1) {
            _adherents[index] = {..._adherents[index], ...updatedAdherent};
            _cache.removeWhere((key, value) => key > 1);
            _cache[1] = {'data': List.from(_adherents), 'timestamp': DateTime.now()};
            _filterAdherents();
          }
        });
        _showSnackBar('Adhérent mis à jour avec succès');
      }
    } catch (e) {
      _showSnackBar('Erreur lors de la mise à jour: $e', isError: true);
    }
  }

  Future<void> _deleteAdherent(String adherentId) async {
    try {
      await _databaseService.deleteAdherent(adherentId);
      if (mounted) {
        setState(() {
          _adherents.removeWhere((adherent) => adherent['id'] == adherentId);
          _cache.removeWhere((key, value) => key > 1);
          _cache[1] = {'data': List.from(_adherents), 'timestamp': DateTime.now()};
          _filterAdherents();
        });
        _showSnackBar('Adhérent supprimé avec succès');
      }
    } catch (e) {
      _showSnackBar('Erreur lors de la suppression: $e', isError: true);
    }
  }

  void _addAdherent() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) => const AddAdherentPage(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(1.0, 0.0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            )),
            child: child,
          );
        },
      ),
    ).then((value) {
      if (value == true && mounted) {
        _page = 1;
        _hasMore = true;
        _cache.clear();
        _loadAdherents();
      }
    });
  }

  void _editAdherent(String adherentId, Map<String, dynamic> adherent) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      enableDrag: true,
      isDismissible: true,
      builder: (context) => EditAdherentBottomSheet(
        adherentId: adherentId,
        adherent: adherent,
        onSave: (updatedAdherent) => _updateAdherent(adherentId, updatedAdherent),
      ),
    );
  }

  void _addSubscription(String adherentId, Map<String, dynamic> adherent) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AddSubscriptionPage(adherentId: adherentId, adherent: adherent),
      ),
    ).then((value) {
      if (value == true && mounted) {
        _page = 1;
        _hasMore = true;
        _cache.clear();
        _loadAdherents();
      }
    });
  }

  void _showDeleteConfirmation(String adherentId, String nom, String prenom) {
    HapticFeedback.mediumImpact();
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          elevation: 8,
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.errorColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.warning_rounded,
                  color: AppColors.errorColor,
                  size: 20,
                  semanticLabel: 'Avertissement',
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Attention !',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textColor,
                ),
                semanticsLabel: 'Avertissement de suppression',
              ),
            ],
          ),
          content: Text(
            'Voulez-vous vraiment supprimer l\'adhérent "$nom $prenom" ?\n\nCette action ne peut pas être annulée.',
            style: GoogleFonts.inter(
              fontSize: 12,
              color: AppColors.secondaryTextColor,
              height: 1.4,
            ),
            semanticsLabel: 'Confirmation de suppression de l\'adhérent $nom $prenom',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              style: TextButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              ),
              child: Text(
                'Annuler',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.secondaryTextColor,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop();
                _deleteAdherent(adherentId);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.errorColor,
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
              child: Text(
                'Supprimer',
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                semanticsLabel: 'Supprimer l\'adhérent',
              ),
            ),
          ],
        );
      },
    );
  }

  void _viewProfile(String adherentId, Map<String, dynamic> adherent) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AdherentProfilePage(adherentId: adherentId, adherent: adherent),
      ),
    );
  }

  void _onSearchTextChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      _filterAdherents();
    });
  }

  Future<void> _handleRefresh() async {
    HapticFeedback.mediumImpact();
    _page = 1;
    _hasMore = true;
    _cache.clear();
    await _loadAdherents();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      body: RefreshIndicator(
        onRefresh: _handleRefresh,
        color: AppColors.primaryColor,
        backgroundColor: Colors.white,
        strokeWidth: 2.5,
        displacement: 100,
        edgeOffset: 100,
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverAppBar(
              expandedHeight: 120.0,
              floating: true,
              pinned: true,
              elevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: LayoutBuilder(
                builder: (context, constraints) {
                  final isMobile = constraints.maxWidth < 400;
                  return Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [AppColors.primaryColor, AppColors.primaryColor.withOpacity(0.9)],
                      ),
                      borderRadius: const BorderRadius.only(
                        bottomLeft: Radius.circular(24),
                        bottomRight: Radius.circular(24),
                      ),
                    ),
                    child: FlexibleSpaceBar(
                      centerTitle: false,
                      titlePadding: EdgeInsets.only(left: isMobile ? 16 : 20, bottom: isMobile ? 12 : 16),
                      title: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gestion des Adhérents',
                            style: GoogleFonts.inter(
                              fontSize: isMobile ? 13 : 15, // Reduced font size
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            semanticsLabel: 'Gestion des Adhérents',
                          ),
                          Text(
                            '${_adherents.length} adhérents • ${_filteredAdherents.length} affichés',
                            style: GoogleFonts.inter(
                              fontSize: isMobile ? 8 : 10, // Reduced font size
                              fontWeight: FontWeight.w400,
                              color: Colors.white.withOpacity(0.8),
                            ),
                            semanticsLabel: '${_adherents.length} adhérents, ${_filteredAdherents.length} affichés',
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    FadeTransition(
                      opacity: _fadeAnimation,
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final isMobile = constraints.maxWidth < 400;
                          return Stack(
                            children: [
                              Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(16),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: TextField(
                                  controller: _searchController,
                                  style: GoogleFonts.inter(
                                    fontSize: isMobile ? 12 : 13,
                                    color: AppColors.textColor,
                                  ),
                                  decoration: InputDecoration(
                                    hintText: 'Rechercher un adhérent...',
                                    hintStyle: GoogleFonts.inter(
                                      fontSize: isMobile ? 12 : 13,
                                      color: AppColors.hintTextColor,
                                    ),
                                    prefixIcon: AnimatedContainer(
                                      duration: const Duration(milliseconds: 200),
                                      margin: const EdgeInsets.all(8),
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: AppColors.primaryColor.withOpacity(_isFiltering ? 0.2 : 0.1),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.search_rounded,
                                        color: AppColors.primaryColor,
                                        size: 16,
                                        semanticLabel: 'Rechercher',
                                      ),
                                    ),
                                    suffixIcon: _searchController.text.isNotEmpty
                                        ? IconButton(
                                            icon: Icon(
                                              Icons.clear_rounded,
                                              color: AppColors.hintTextColor,
                                              size: 16,
                                              semanticLabel: 'Effacer la recherche',
                                            ),
                                            onPressed: () {
                                              _searchController.clear();
                                              if (mounted) {
                                                _filterAdherents();
                                              }
                                            },
                                          )
                                        : null,
                                    filled: true,
                                    fillColor: Colors.white,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide.none,
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(
                                        color: AppColors.borderColor,
                                        width: 1,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(16),
                                      borderSide: BorderSide(
                                        color: AppColors.primaryColor,
                                        width: 1.5,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                ),
                              ),
                              if (_isFiltering)
                                Positioned(
                                  bottom: 0,
                                  left: 0,
                                  right: 0,
                                  child: LinearProgressIndicator(
                                    backgroundColor: Colors.transparent,
                                    valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryColor.withOpacity(0.3)),
                                    minHeight: 2,
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
            if (_isLoading && _adherents.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: CircularProgressIndicator(
                          color: AppColors.primaryColor,
                          strokeWidth: 2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _isFiltering ? 'Filtrage en cours...' : 'Chargement des adhérents...',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.secondaryTextColor,
                          fontWeight: FontWeight.w500,
                        ),
                        semanticsLabel: _isFiltering ? 'Filtrage en cours' : 'Chargement des adhérents',
                      ),
                    ],
                  ),
                ),
              )
            else if (_filteredAdherents.isEmpty)
              _buildEmptyState()
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == _filteredAdherents.length) {
                        return Padding(
                          padding: const EdgeInsets.all(16),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: AppColors.primaryColor,
                              strokeWidth: 2,
                            ),
                          ),
                        );
                      }
                      if (index == _filteredAdherents.length - 10 && !_isLoading && _hasMore) {
                        _loadAdherents(loadMore: true);
                      }
                      final adherent = _filteredAdherents[index];
                      return AnimatedBuilder(
                        animation: _fadeController,
                        builder: (context, child) {
                          final animation = Tween<double>(begin: 0.0, end: 1.0).animate(
                            CurvedAnimation(
                              parent: _fadeController,
                              curve: Interval(
                                (index * 0.1).clamp(0.0, 1.0),
                                1.0,
                                curve: Curves.easeOut,
                              ),
                            ),
                          );
                          return FadeTransition(
                            opacity: animation,
                            child: SlideTransition(
                              position: Tween<Offset>(
                                begin: const Offset(0, 0.1),
                                end: Offset.zero,
                              ).animate(animation),
                              child: child,
                            ),
                          );
                        },
                        child: _buildModernAdherentCard(adherent, index),
                      );
                    },
                    childCount: _filteredAdherents.length + (_hasMore && !_isLoading ? 1 : 0),
                  ),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: AnimatedBuilder(
        animation: _scaleController,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _scaleController.value * 10),
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primaryColor.withOpacity(0.2),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: FloatingActionButton.extended(
                  onPressed: _addAdherent,
                  backgroundColor: AppColors.primaryColor,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  icon: const Icon(
                    Icons.add_rounded,
                    color: Colors.white,
                    size: 18,
                    semanticLabel: 'Ajouter un adhérent',
                  ),
                  label: Text(
                    'Nouvel Adhérent',
                    style: GoogleFonts.inter(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return SliverFillRemaining(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isMobile = constraints.maxWidth < 400;
          return Center(
            child: Padding(
              padding: EdgeInsets.all(isMobile ? 32 : 40),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: isMobile ? 120 : 140,
                    height: isMobile ? 120 : 140,
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withOpacity(0.05),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _searchController.text.isNotEmpty
                          ? Icons.search_off_rounded
                          : Icons.person_add_alt_1_rounded,
                      size: isMobile ? 60 : 70,
                      color: AppColors.primaryColor.withOpacity(0.8),
                      semanticLabel: _searchController.text.isNotEmpty
                          ? 'Aucun résultat'
                          : 'Ajouter un adhérent',
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    _searchController.text.isNotEmpty
                        ? 'Aucun résultat trouvé'
                        : 'Aucun adhérent enregistré',
                    style: GoogleFonts.inter(
                      fontSize: isMobile ? 18 : 20,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textColor,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    semanticsLabel: _searchController.text.isNotEmpty
                        ? 'Aucun résultat trouvé'
                        : 'Aucun adhérent enregistré',
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _searchController.text.isNotEmpty
                        ? 'Essayez avec d\'autres termes de recherche'
                        : 'Ajoutez votre premier adhérent pour commencer',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.inter(
                      fontSize: isMobile ? 12 : 13,
                      color: AppColors.secondaryTextColor,
                      height: 1.5,
                    ),
                    semanticsLabel: _searchController.text.isNotEmpty
                        ? 'Essayez avec d\'autres termes'
                        : 'Ajoutez votre premier adhérent',
                  ),
                  if (_searchController.text.isEmpty) ...[
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      onPressed: _addAdherent,
                      icon: const Icon(
                        Icons.add_rounded,
                        size: 16,
                        semanticLabel: 'Ajouter',
                      ),
                      label: Text(
                        'Ajouter un adhérent',
                        style: GoogleFonts.inter(
                          fontSize: isMobile ? 12 : 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: BorderSide(color: AppColors.primaryColor),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildModernAdherentCard(Map<String, dynamic> adherent, int index) {
    final nom = (adherent['nom'] as String?) ?? '';
    final prenom = (adherent['prenom'] as String?) ?? '';
    final matricule = (adherent['matricule'] as String?) ?? 'Non défini';
    final telephone = (adherent['telephone'] as String?) ?? 'Non défini';
    final email = (adherent['email'] as String?) ?? 'Non défini';
    final id = adherent['id'] as String?;

    if (id == null) {
      return const SizedBox.shrink();
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 400;
        final fontSizeTitle = isMobile ? 14.0 : 15.0;
        final fontSizeLabel = isMobile ? 10.0 : 11.0;
        final iconSize = isMobile ? 12.0 : 13.0;
        final buttonSize = isMobile ? 28.0 : 30.0;

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Material(
            borderRadius: BorderRadius.circular(16),
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () {
                HapticFeedback.lightImpact();
                _viewProfile(id, adherent);
              },
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primaryColor,
                            AppColors.primaryColor.withOpacity(0.8),
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        border: Border.all(color: Colors.white, width: 2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.1),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          nom.isNotEmpty ? nom[0].toUpperCase() : 'A',
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontSize: 18,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$nom $prenom',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: fontSizeTitle,
                              color: AppColors.textColor,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 8,
                            runSpacing: 4,
                            children: [
                              _buildMiniChip(
                                icon: Icons.badge_outlined,
                                text: matricule,
                                color: AppColors.primaryColor,
                                fontSize: fontSizeLabel,
                                iconSize: iconSize,
                              ),
                              if (telephone != 'Non défini')
                                _buildMiniChip(
                                  icon: Icons.phone_outlined,
                                  text: telephone,
                                  color: AppColors.accentColor,
                                  fontSize: fontSizeLabel,
                                  iconSize: iconSize,
                                ),
                            ],
                          ),
                          if (email != 'Non défini') ...[
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(
                                  Icons.email_outlined,
                                  size: iconSize,
                                  color: AppColors.secondaryTextColor,
                                ),
                                const SizedBox(width: 4),
                                Expanded(
                                  child: Text(
                                    email,
                                    style: GoogleFonts.inter(
                                      fontSize: fontSizeLabel,
                                      color: AppColors.secondaryTextColor,
                                      fontWeight: FontWeight.w400,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Semantics(
                          button: true,
                          label: 'Modifier',
                          child: _buildMiniActionButton(
                            icon: Icons.edit_outlined,
                            color: AppColors.primaryColor,
                            tooltip: 'Modifier',
                            onPressed: () => _editAdherent(id, adherent),
                            size: buttonSize,
                            iconSize: iconSize,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Semantics(
                          button: true,
                          label: 'Abonnement',
                          child: _buildMiniActionButton(
                            icon: Icons.subscriptions_outlined,
                            color: AppColors.warningColor,
                            tooltip: 'Abonnement',
                            onPressed: () => _addSubscription(id, adherent),
                            size: buttonSize,
                            iconSize: iconSize,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Semantics(
                          button: true,
                          label: 'Supprimer',
                          child: _buildMiniActionButton(
                            icon: Icons.delete_outlined,
                            color: AppColors.errorColor,
                            tooltip: 'Supprimer',
                            onPressed: () => _showDeleteConfirmation(id, nom, prenom),
                            size: buttonSize,
                            iconSize: iconSize,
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
    );
  }

  Widget _buildMiniActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onPressed,
    required double size,
    required double iconSize,
  }) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: color.withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onPressed,
          onTapDown: (_) => HapticFeedback.lightImpact(),
          child: Tooltip(
            message: tooltip,
            preferBelow: false,
            child: Icon(
              icon,
              size: iconSize,
              color: color,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMiniChip({
    required IconData icon,
    required String text,
    required Color color,
    required double fontSize,
    required double iconSize,
  }) {
    final displayText = text.length > 15 ? '${text.substring(0, 13)}...' : text;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: iconSize,
            color: color,
          ),
          const SizedBox(width: 3),
          Text(
            displayText,
            style: GoogleFonts.inter(
              fontSize: fontSize,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class EditAdherentBottomSheet extends StatefulWidget {
  final String adherentId;
  final Map<String, dynamic> adherent;
  final Function(Map<String, dynamic>) onSave;

  const EditAdherentBottomSheet({
    required this.adherentId,
    required this.adherent,
    required this.onSave,
    super.key,
  });

  @override
  _EditAdherentBottomSheetState createState() => _EditAdherentBottomSheetState();
}

class _EditAdherentBottomSheetState extends State<EditAdherentBottomSheet>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nomController;
  late TextEditingController _prenomController;
  late TextEditingController _matriculeController;
  late TextEditingController _telephoneController;
  late TextEditingController _emailController;
  late AnimationController _slideController;
  late Animation<Offset> _slideAnimation;
  late AnimationController _shakeController;

  @override
  void initState() {
    super.initState();
    _nomController = TextEditingController(text: widget.adherent['nom'] as String? ?? '');
    _prenomController = TextEditingController(text: widget.adherent['prenom'] as String? ?? '');
    _matriculeController = TextEditingController(text: widget.adherent['matricule'] as String? ?? '');
    _telephoneController = TextEditingController(text: widget.adherent['telephone'] as String? ?? '');
    _emailController = TextEditingController(text: widget.adherent['email'] as String? ?? '');

    _slideController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.2),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOut,
    ));

    _shakeController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _slideController.forward();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _prenomController.dispose();
    _matriculeController.dispose();
    _telephoneController.dispose();
    _emailController.dispose();
    _slideController.dispose();
    _shakeController.dispose();
    super.dispose();
  }

  void _saveChanges() {
    if (_formKey.currentState!.validate()) {
      final updatedAdherent = {
        'nom': _nomController.text.trim(),
        'prenom': _prenomController.text.trim(),
        'matricule': _matriculeController.text.trim(),
        'telephone': _telephoneController.text.trim().isEmpty ? null : _telephoneController.text.trim(),
        'email': _emailController.text.trim(),
      };
      widget.onSave(updatedAdherent);
      Navigator.pop(context);
    } else {
      _shakeController.forward(from: 0);
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isMobile = constraints.maxWidth < 400;
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.85,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
            ),
          ),
          child: SlideTransition(
            position: _slideAnimation,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  margin: const EdgeInsets.only(top: 12),
                  width: 40,
                  height: 5,
                  decoration: BoxDecoration(
                    color: AppColors.borderColor,
                    borderRadius: BorderRadius.circular(2.5),
                  ),
                ),
                Container(
                  padding: EdgeInsets.all(isMobile ? 16 : 20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: AppColors.primaryColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          color: AppColors.primaryColor,
                          size: 18,
                          semanticLabel: 'Modifier',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Modifier l\'Adhérent',
                              style: GoogleFonts.inter(
                                fontSize: isMobile ? 16 : 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textColor,
                              ),
                              semanticsLabel: 'Modifier l\'adhérent',
                            ),
                            Text(
                              'Mettez à jour les informations',
                              style: GoogleFonts.inter(
                                fontSize: isMobile ? 12 : 13,
                                color: AppColors.secondaryTextColor,
                              ),
                              semanticsLabel: 'Mettez à jour les informations de l\'adhérent',
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        icon: Container(
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            color: AppColors.backgroundColor,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.close_rounded,
                            color: AppColors.secondaryTextColor,
                            size: 18,
                            semanticLabel: 'Fermer',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: EdgeInsets.symmetric(horizontal: isMobile ? 16 : 20, vertical: 8),
                    child: AnimatedBuilder(
                      animation: _shakeController,
                      builder: (context, child) {
                        return Transform.translate(
                          offset: Offset(
                            8 * sin(4 * pi * _shakeController.value),
                            0,
                          ),
                          child: child,
                        );
                      },
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            _buildFormField(
                              controller: _nomController,
                              label: 'Nom',
                              hint: 'Nom de famille',
                              icon: Icons.person_outline_rounded,
                              isRequired: true,
                              validator: (value) => value!.isEmpty ? 'Nom requis' : null,
                              fontSize: isMobile ? 12 : 13,
                              iconSize: isMobile ? 16 : 18,
                              semanticsLabel: 'Nom de l\'adhérent',
                            ),
                            const SizedBox(height: 16),
                            _buildFormField(
                              controller: _prenomController,
                              label: 'Prénom',
                              hint: 'Prénom',
                              icon: Icons.person_outline_rounded,
                              isRequired: true,
                              validator: (value) => value!.isEmpty ? 'Prénom requis' : null,
                              fontSize: isMobile ? 12 : 13,
                              iconSize: isMobile ? 16 : 18,
                              semanticsLabel: 'Prénom de l\'adhérent',
                            ),
                            const SizedBox(height: 16),
                            _buildFormField(
                              controller: _matriculeController,
                              label: 'Matricule',
                              hint: 'Matricule unique',
                              icon: Icons.badge_rounded,
                              helperText: 'Identifiant unique de l\'adhérent',
                              validator: (value) => value!.isEmpty ? 'Matricule requis' : null,
                              fontSize: isMobile ? 12 : 13,
                              iconSize: isMobile ? 16 : 18,
                              semanticsLabel: 'Matricule de l\'adhérent',
                            ),
                            const SizedBox(height: 16),
                            _buildFormField(
                              controller: _telephoneController,
                              label: 'Téléphone',
                              hint: 'Numéro de téléphone',
                              icon: Icons.phone_rounded,
                              keyboardType: TextInputType.phone,
                              validator: (value) {
                                if (value != null && value.isNotEmpty) {
                                  if (!RegExp(r'^\+?\d{9,15}$').hasMatch(value)) {
                                    return 'Numéro de téléphone invalide';
                                  }
                                }
                                return null;
                              },
                              fontSize: isMobile ? 12 : 13,
                              iconSize: isMobile ? 16 : 18,
                              semanticsLabel: 'Numéro de téléphone de l\'adhérent',
                            ),
                            const SizedBox(height: 16),
                            _buildFormField(
                              controller: _emailController,
                              label: 'Email',
                              hint: 'Adresse email',
                              icon: Icons.email_rounded,
                              isRequired: true,
                              keyboardType: TextInputType.emailAddress,
                              validator: (value) {
                                if (value == null || value.isEmpty) return 'Email requis';
                                if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(value)) {
                                  return 'Email invalide';
                                }
                                return null;
                              },
                              fontSize: isMobile ? 12 : 13,
                              iconSize: isMobile ? 16 : 18,
                              semanticsLabel: 'Email de l\'adhérent',
                            ),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton(
                                    onPressed: () => Navigator.pop(context),
                                    style: OutlinedButton.styleFrom(
                                      side: BorderSide(color: AppColors.borderColor),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                    ),
                                    child: Text(
                                      'Annuler',
                                      style: GoogleFonts.inter(
                                        fontSize: isMobile ? 12 : 13,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.secondaryTextColor,
                                      ),
                                      semanticsLabel: 'Annuler les modifications',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 2,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppColors.primaryColor,
                                          AppColors.primaryColor.withOpacity(0.8),
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      boxShadow: [
                                        BoxShadow(
                                          color: AppColors.primaryColor.withOpacity(0.3),
                                          blurRadius: 8,
                                          offset: const Offset(0, 3),
                                        ),
                                      ],
                                    ),
                                    child: ElevatedButton(
                                      onPressed: _saveChanges,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        shadowColor: Colors.transparent,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(10),
                                        ),
                                        padding: const EdgeInsets.symmetric(vertical: 14),
                                      ),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          const Icon(
                                            Icons.save_rounded,
                                            size: 18,
                                            semanticLabel: 'Enregistrer',
                                          ),
                                          const SizedBox(width: 8),
                                          Text(
                                            'Enregistrer',
                                            style: GoogleFonts.inter(
                                              fontSize: isMobile ? 12 : 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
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
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool isRequired = false,
    String? helperText,
    bool readOnly = false,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    required double fontSize,
    required double iconSize,
    required String semanticsLabel,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            text: label,
            style: GoogleFonts.inter(
              fontSize: fontSize,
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
          child: TextFormField(
            controller: controller,
            readOnly: readOnly,
            keyboardType: keyboardType,
            validator: validator,
            style: GoogleFonts.inter(
              fontSize: fontSize,
              color: readOnly ? AppColors.hintTextColor : AppColors.textColor,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(
                fontSize: fontSize,
                color: AppColors.hintTextColor,
              ),
              prefixIcon: Container(
                margin: const EdgeInsets.all(8),
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  icon,
                  color: AppColors.primaryColor,
                  size: iconSize,
                  semanticLabel: semanticsLabel,
                ),
              ),
              filled: true,
              fillColor: readOnly ? AppColors.backgroundColor : Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: AppColors.borderColor,
                  width: 1,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: AppColors.primaryColor,
                  width: 1.5,
                ),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: AppColors.errorColor,
                  width: 1.5,
                ),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: AppColors.errorColor,
                  width: 1.5,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
              errorStyle: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.errorColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
        if (helperText != null) ...[
          const SizedBox(height: 4),
          Text(
            helperText,
            style: GoogleFonts.inter(
              fontSize: 11,
              color: AppColors.hintTextColor,
              fontStyle: FontStyle.italic,
            ),
            semanticsLabel: helperText,
          ),
        ],
      ],
    );
  }
}