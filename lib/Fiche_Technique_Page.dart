import 'dart:typed_data';
import 'package:aqa_app/Add_Adherent_Page.dart';
import 'package:aqa_app/App_Colors.dart';
import 'package:aqa_app/Database_Service.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:fl_chart/fl_chart.dart';
import 'dart:ui' as ui;

class FicheTechniquePage extends StatefulWidget {
  final String adherentId;
  final Map<String, dynamic> adherentData;
  final String? subscriptionId; // Optional subscriptionId for filtering

  const FicheTechniquePage({
    super.key,
    required this.adherentId,
    required this.adherentData,
    this.subscriptionId,
  });

  @override
  _FicheTechniquePageState createState() => _FicheTechniquePageState();
}

class _FicheTechniquePageState extends State<FicheTechniquePage> {
  final DbService _dbService = DbService();
  Map<String, List<Map<String, dynamic>>> _seancesByMonth = {};
  List<Map<String, dynamic>> _allSeances = [];
  Map<String, dynamic> _summaryData = {
    'year': 'N/A',
    'totalSeances': 0,
    'presentSeances': 0,
    'absentSeances': 0,
    'totalScore': 0,
    'totalDistance': 0,
  };
  bool _isLoading = true;
  GlobalKey _chartKey = GlobalKey();
  Uint8List? _chartImage;

  final Map<String, int> _phaseCoefficients = {
    'Initiation': 1,
    'Crawl': 2,
    'Dos': 3,
    'Brasse': 4,
    'Papillon': 5,
    'Entraînement d\'élite': 6,
  };

  @override
  void initState() {
    super.initState();
    _loadSeances();
  }

  Future<void> _loadSeances() async {
    try {
      setState(() {
        _isLoading = true;
      });

      final seancesByMonth = <String, List<Map<String, dynamic>>>{};
      final allSeances = <Map<String, dynamic>>[];
      int totalSeances = 0;
      int presentSeances = 0;
      int absentSeances = 0;
      int totalScore = 0;
      int totalDistance = 0;
      String year = 'N/A';

      if (widget.subscriptionId != null) {
        // Fetch sessions for a specific subscription
        final seances = await _dbService.getSeancesBySubscription(widget.adherentId, widget.subscriptionId!);
        final subscription = (await _dbService.getSubscriptionsByAdherentId(widget.adherentId))
            .firstWhere((sub) => sub['id'] == widget.subscriptionId, orElse: () => {});
        final startDate = subscription['startDate'] is Timestamp
            ? (subscription['startDate'] as Timestamp).toDate()
            : DateTime.tryParse(subscription['startDate'].toString()) ?? DateTime.now();
        final monthKey = DateFormat('MM/yyyy').format(startDate);

        if (seances.isNotEmpty) {
          seancesByMonth[monthKey] = seances.map((s) => {...s, 'abonnement': subscription}).toList();
          allSeances.addAll(seances.map((s) => {...s, 'abonnement': subscription}));
        }

        totalSeances = seances.length;
        for (var seance in seances) {
          if (seance['assiduite'] == 'Présent') {
            presentSeances++;
            totalScore += _calculateWeightedScore(seance);
            totalDistance += (seance['distanceNagee'] as int? ?? 0);
          } else {
            absentSeances++;
          }
        }

        year = startDate.year.toString();
      } else {
        // Fetch sessions for all subscriptions
        final subscriptions = await _dbService.getSubscriptionsByAdherentId(widget.adherentId);
        for (var abonnement in subscriptions) {
          final seances = await _dbService.getSeancesBySubscription(widget.adherentId, abonnement['id']);
          final startDate = abonnement['startDate'] is Timestamp
              ? (abonnement['startDate'] as Timestamp).toDate()
              : DateTime.tryParse(abonnement['startDate'].toString()) ?? DateTime.now();
          final monthKey = DateFormat('MM/yyyy').format(startDate);

          if (!seancesByMonth.containsKey(monthKey)) {
            seancesByMonth[monthKey] = [];
          }
          seancesByMonth[monthKey]!.addAll(seances.map((s) => {...s, 'abonnement': abonnement}));
          allSeances.addAll(seances.map((s) => {...s, 'abonnement': abonnement}));

          totalSeances += seances.length;
          for (var seance in seances) {
            if (seance['assiduite'] == 'Présent') {
              presentSeances++;
              totalScore += _calculateWeightedScore(seance);
              totalDistance += (seance['distanceNagee'] as int? ?? 0);
            } else {
              absentSeances++;
            }
          }

          if (year == 'N/A' || startDate.year.toString().compareTo(year) > 0) {
            year = startDate.year.toString();
          }
        }
      }

      seancesByMonth.forEach((month, seances) {
        seances.sort((a, b) => (b['date'] as Timestamp).compareTo(a['date']));
      });

      allSeances.sort((a, b) => (a['date'] as Timestamp).compareTo(b['date']));

      setState(() {
        _seancesByMonth = Map.fromEntries(
          seancesByMonth.entries.toList()
            ..sort((a, b) {
              final dateA = DateFormat('MM/yyyy').parse(a.key);
              final dateB = DateFormat('MM/yyyy').parse(b.key);
              return dateB.compareTo(dateA);
            }),
        );
        _allSeances = allSeances;
        _summaryData = {
          'year': year,
          'totalSeances': totalSeances,
          'presentSeances': presentSeances,
          'absentSeances': absentSeances,
          'totalScore': totalScore,
          'totalDistance': totalDistance,
        };
        _isLoading = false;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Erreur lors du chargement des séances : $e')),
      );
      setState(() {
        _isLoading = false;
      });
    }
  }

  int _calculateWeightedScore(Map<String, dynamic> seance) {
    if (seance['assiduite'] != 'Présent') return 0;
    final competences = seance['competences'] as Map<String, dynamic>? ?? {};
    final phase = seance['phase'] as String;
    final coefficient = _phaseCoefficients[phase] ?? 1;
    int scoreSum = 0;
    competences.forEach((key, value) {
      final parts = (value as String).split('/');
      final current = int.tryParse(parts[0]) ?? 0;
      scoreSum += current;
    });
    return scoreSum * coefficient;
  }

  Map<String, dynamic> _calculateMonthSummary(List<Map<String, dynamic>> seances) {
    int totalScore = 0;
    int totalDistance = 0;

    for (var seance in seances) {
      if (seance['assiduite'] == 'Présent') {
        totalScore += _calculateWeightedScore(seance);
        totalDistance += (seance['distanceNagee'] as int? ?? 0);
      }
    }

    return {
      'totalScore': totalScore,
      'totalDistance': totalDistance,
    };
  }

  String _formatDate(Timestamp timestamp) {
    return DateFormat('dd/MM/yyyy').format(timestamp.toDate());
  }

  String _formatDateForChart(Timestamp timestamp) {
    return DateFormat('dd/MM').format(timestamp.toDate());
  }

  String _formatTime(Timestamp timestamp) {
    return DateFormat('HH:mm').format(timestamp.toDate());
  }

  List<MapEntry<String, dynamic>> _sortCompetences(Map<String, dynamic> competences) {
    final sortedEntries = competences.entries.toList()..sort((a, b) => a.key.compareTo(b.key));
    return sortedEntries;
  }

  Widget _buildCompetenceStars(Map<String, dynamic> competences) {
    final sortedCompetences = _sortCompetences(competences);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: sortedCompetences.map((e) {
        final parts = (e.value as String).split('/');
        final current = int.tryParse(parts[0]) ?? 0;
        final total = int.tryParse(parts[1]) ?? 10;
        final stars = List.generate(current, (_) => '★').join() +
            List.generate(total - current, (_) => '☆').join();
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: Row(
            children: [
              const Text(
                '★ ',
                style: TextStyle(fontSize: 14, color: Colors.amber),
              ),
              Text(
                '${e.key.replaceAll('_', ' ').toTitleCase()}: ',
                style: GoogleFonts.poppins(fontSize: 14),
              ),
              Text(
                stars,
                style: GoogleFonts.poppins(
                  fontSize: 14,
                  color: Colors.amber,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  String _formatCompetencesForPdf(Map<String, dynamic> competences) {
    final sortedCompetences = _sortCompetences(competences);
    return sortedCompetences.map((e) {
      final parts = (e.value as String).split('/');
      final current = int.tryParse(parts[0]) ?? 0;
      final total = int.tryParse(parts[1]) ?? 10;
      return '${e.key.replaceAll('_', ' ').toTitleCase()}: $current/$total';
    }).join(', ');
  }

  Widget _buildSummaryCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          gradient: AppColors.secondaryGradient,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: AppColors.shadowColor.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Résumé Technique (${_summaryData['year']})',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textColor,
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Icon(Icons.event, color: AppColors.accentColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Séances Totales: ${_summaryData['totalSeances']}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Présent: ${_summaryData['presentSeances']}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.cancel, color: Colors.red, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Absent: ${_summaryData['absentSeances']}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.score, color: AppColors.accentColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Somme des Notes: ${_summaryData['totalScore']}',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.pool, color: AppColors.accentColor, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Distance Nagée: ${_summaryData['totalDistance']} m',
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    color: AppColors.textColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEvolutionChart() {
    if (_allSeances.isEmpty) {
      return Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            'Aucune donnée pour afficher l\'évolution.',
            style: GoogleFonts.poppins(
              fontSize: 16,
              color: AppColors.secondaryTextColor,
            ),
          ),
        ),
      );
    }

    final spots = <FlSpot>[];
    final List<String> dates = [];
    final List<String> uniqueDates = [];
    final Map<String, int> dateToIndex = {};

    for (int i = 0; i < _allSeances.length; i++) {
      final seance = _allSeances[i];
      final score = _calculateWeightedScore(seance).toDouble();
      final dateStr = _formatDateForChart(seance['date']);
      spots.add(FlSpot(i.toDouble(), score));
      dates.add(dateStr);

      if (!uniqueDates.contains(dateStr)) {
        uniqueDates.add(dateStr);
        dateToIndex[dateStr] = i;
      }
    }

    double maxY = spots.isNotEmpty ? spots.map((spot) => spot.y).reduce((a, b) => a > b ? a : b) : 10;
    maxY = (maxY + 10).ceilToDouble();

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: AppColors.secondaryGradient,
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Score par séance',
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.accentColor,
              ),
            ),
            const SizedBox(height: 16),
            RepaintBoundary(
              key: _chartKey,
              child: SizedBox(
                height: 300,
                child: LineChart(
                  LineChartData(
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (value) {
                        return FlLine(
                          color: AppColors.secondaryTextColor.withOpacity(0.2),
                          strokeWidth: 1,
                        );
                      },
                    ),
                    titlesData: FlTitlesData(
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 40,
                          getTitlesWidget: (value, meta) {
                            if (value % 5 == 0) {
                              return Text(
                                value.toInt().toString(),
                                style: GoogleFonts.poppins(
                                  fontSize: 12,
                                  color: AppColors.secondaryTextColor,
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 30,
                          getTitlesWidget: (value, meta) {
                            final index = value.toInt();

                            return const SizedBox.shrink();
                          },
                        ),
                      ),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    ),
                    borderData: FlBorderData(show: false),
                    minX: 0,
                    maxX: (spots.length - 1).toDouble(),
                    minY: 0,
                    maxY: maxY,
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        color: AppColors.accentColor,
                        dotData: FlDotData(
                          show: true,
                          getDotPainter: (spot, percent, barData, index) {
                            return FlDotCirclePainter(
                              radius: 4,
                              color: AppColors.accentColor,
                              strokeWidth: 2,
                              strokeColor: Colors.white,
                            );
                          },
                        ),
                        belowBarData: BarAreaData(
                          show: true,
                          gradient: LinearGradient(
                            colors: [
                              AppColors.accentColor.withOpacity(0.3),
                              AppColors.accentColor.withOpacity(0.0),
                            ],
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<Uint8List?> _captureChartImage() async {
    try {
      RenderRepaintBoundary boundary = _chartKey.currentContext!.findRenderObject() as RenderRepaintBoundary;
      ui.Image image = await boundary.toImage(pixelRatio: 2.0);
      ByteData? byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (e) {
      print('Erreur lors de la capture du graphe : $e');
      return null;
    }
  }

  Future<Uint8List> _generateFicheTechniquePdf() async {
    final pdf = pw.Document();
    final font = await PdfGoogleFonts.poppinsRegular();
    final boldFont = await PdfGoogleFonts.poppinsBold();

    _chartImage = await _captureChartImage();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(16),
        header: (context) => PwHeader(
          font: font,
          boldFont: boldFont,
          adherentData: widget.adherentData,
        ).build(),
        footer: (context) => pw.Container(
          alignment: pw.Alignment.center,
          margin: const pw.EdgeInsets.only(top: 8),
          child: pw.Text(
            'Page ${context.pageNumber} de ${context.pagesCount}',
            style: pw.TextStyle(font: font, fontSize: 10, color: PdfColors.grey),
          ),
        ),
        build: (pw.Context context) {
          final List<pw.Widget> content = [];

          content.add(
            pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 16),
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: AppColorsPdf.accentColor, width: 1),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Informations Personnelles',
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 16,
                      color: AppColorsPdf.textColor,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Nom: ${widget.adherentData['nom'] ?? 'Inconnu'}',
                              style: pw.TextStyle(font: font, fontSize: 10),
                            ),
                            pw.Text(
                              'Prénom: ${widget.adherentData['prenom'] ?? 'Inconnu'}',
                              style: pw.TextStyle(font: font, fontSize: 10),
                            ),
                            pw.Text(
                              'Matricule: ${widget.adherentData['matricule'] ?? 'N/A'}',
                              style: pw.TextStyle(font: font, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text(
                              'Téléphone: ${widget.adherentData['telephone'] ?? 'N/A'}',
                              style: pw.TextStyle(font: font, fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );

          content.add(
            pw.Container(
              margin: const pw.EdgeInsets.only(bottom: 16),
              padding: const pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: AppColorsPdf.accentColor, width: 1),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'Résumé Technique (${_summaryData['year']})',
                    style: pw.TextStyle(
                      font: boldFont,
                      fontSize: 16,
                      color: AppColorsPdf.textColor,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  pw.Row(
                    mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                    children: [
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('Séances Totales: ${_summaryData['totalSeances']}', style: pw.TextStyle(font: font, fontSize: 10)),
                            pw.Text('Présent: ${_summaryData['presentSeances']}', style: pw.TextStyle(font: font, fontSize: 10)),
                            pw.Text('Absent: ${_summaryData['absentSeances']}', style: pw.TextStyle(font: font, fontSize: 10)),
                          ],
                        ),
                      ),
                      pw.Expanded(
                        child: pw.Column(
                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                          children: [
                            pw.Text('Somme des Notes: ${_summaryData['totalScore']}', style: pw.TextStyle(font: font, fontSize: 10)),
                            pw.Text('Distance Nagée: ${_summaryData['totalDistance']} m', style: pw.TextStyle(font: font, fontSize: 10)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );

          if (_chartImage != null) {
            content.add(
              pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 16),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.center,
                  children: [
                    pw.Text(
                      'Évolution des Notes',
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 16,
                        color: AppColorsPdf.accentColor,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Align(
                      alignment: pw.Alignment.center,
                      child: pw.Image(
                        pw.MemoryImage(_chartImage!),
                        width: 450,
                        height: 250,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          for (var entry in _seancesByMonth.entries) {
            final month = entry.key;
            final seances = entry.value;
            final monthSummary = _calculateMonthSummary(seances);

            content.add(
              pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 16),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      'Mois : $month',
                      style: pw.TextStyle(
                        font: boldFont,
                        fontSize: 16,
                        color: AppColorsPdf.accentColor,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'Séances: ${seances.length} | Notes: ${monthSummary['totalScore']} | Distance: ${monthSummary['totalDistance']} m',
                      style: pw.TextStyle(
                        font: font,
                        fontSize: 12,
                        color: AppColorsPdf.textColor,
                      ),
                    ),
                    pw.SizedBox(height: 8),
                    pw.Table(
                      border: pw.TableBorder.all(color: AppColorsPdf.accentColor),
                      columnWidths: {
                        0: const pw.FixedColumnWidth(100),
                        1: const pw.FixedColumnWidth(80),
                        2: const pw.FixedColumnWidth(80),
                        3: const pw.FixedColumnWidth(150),
                        4: const pw.FixedColumnWidth(50),
                      },
                      children: [
                        pw.TableRow(
                          decoration: pw.BoxDecoration(color: PdfColors.grey200),
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text('Date', style: pw.TextStyle(font: boldFont, fontSize: 10)),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text('Assiduité', style: pw.TextStyle(font: boldFont, fontSize: 10)),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text('Phase', style: pw.TextStyle(font: boldFont, fontSize: 10)),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text('Compétence', style: pw.TextStyle(font: boldFont, fontSize: 10)),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(5),
                              child: pw.Text('Note', style: pw.TextStyle(font: boldFont, fontSize: 10)),
                            ),
                          ],
                        ),
                      ],
                    ),
                    ...seances.expand((seance) {
                      final isPresent = seance['assiduite'] == 'Présent';
                      final borderColor = isPresent ? PdfColors.green : PdfColors.red;
                      final competences = (seance['competences'] as Map<String, dynamic>?) ?? {};
                      final sortedCompetences = _sortCompetences(competences);

                      return sortedCompetences.map((comp) {
                        final parts = (comp.value as String).split('/');
                        final current = int.tryParse(parts[0]) ?? 0;
                        final competenceName = comp.key.replaceAll('_', ' ').toTitleCase();

                        return pw.Container(
                          margin: const pw.EdgeInsets.only(bottom: 10),
                          child: pw.Column(
                            crossAxisAlignment: pw.CrossAxisAlignment.start,
                            children: [
                              pw.Table(
                                border: pw.TableBorder.all(color: borderColor),
                                columnWidths: {
                                  0: const pw.FixedColumnWidth(100),
                                  1: const pw.FixedColumnWidth(80),
                                  2: const pw.FixedColumnWidth(80),
                                  3: const pw.FixedColumnWidth(150),
                                  4: const pw.FixedColumnWidth(50),
                                },
                                children: [
                                  pw.TableRow(
                                    children: [
                                      pw.Padding(
                                        padding: const pw.EdgeInsets.all(5),
                                        child: pw.Column(
                                          crossAxisAlignment: pw.CrossAxisAlignment.start,
                                          children: [
                                            pw.Text(
                                              _formatDate(seance['date']),
                                              style: pw.TextStyle(font: font, fontSize: 10),
                                            ),
                                            pw.SizedBox(height: 2),
                                            pw.Text(
                                              _formatTime(seance['date']),
                                              style: pw.TextStyle(font: font, fontSize: 8, color: PdfColors.grey700),
                                            ),
                                          ],
                                        ),
                                      ),
                                      pw.Padding(
                                        padding: const pw.EdgeInsets.all(5),
                                        child: pw.Text(
                                          seance['assiduite'] ?? 'N/A',
                                          style: pw.TextStyle(
                                            font: font,
                                            fontSize: 10,
                                            color: isPresent ? PdfColors.green : PdfColors.red,
                                          ),
                                        ),
                                      ),
                                      pw.Padding(
                                        padding: const pw.EdgeInsets.all(5),
                                        child: isPresent
                                            ? pw.Text(
                                                seance['phase'] ?? 'N/A',
                                                style: pw.TextStyle(font: font, fontSize: 10),
                                              )
                                            : pw.Container(),
                                      ),
                                      pw.Padding(
                                        padding: const pw.EdgeInsets.all(5),
                                        child: isPresent
                                            ? pw.Text(
                                                competenceName,
                                                style: pw.TextStyle(font: font, fontSize: 10),
                                              )
                                            : pw.Container(),
                                      ),
                                      pw.Padding(
                                        padding: const pw.EdgeInsets.all(5),
                                        child: isPresent
                                            ? pw.Text(
                                                '$current',
                                                style: pw.TextStyle(font: font, fontSize: 10),
                                              )
                                            : pw.Container(),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              if (isPresent && sortedCompetences.indexOf(comp) == sortedCompetences.length - 1)
                                pw.Container(
                                  width: double.infinity,
                                  padding: const pw.EdgeInsets.all(5),
                                  decoration: pw.BoxDecoration(
                                    border: pw.Border(
                                      left: pw.BorderSide(color: borderColor),
                                      right: pw.BorderSide(color: borderColor),
                                      bottom: pw.BorderSide(color: borderColor),
                                    ),
                                  ),
                                  child: pw.Column(
                                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                                    children: [
                                      pw.Row(
                                        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                                        children: [
                                          pw.Text(
                                            'Distance nagée: ${seance['distanceNagee'] ?? 0} m',
                                            style: pw.TextStyle(font: font, fontSize: 10),
                                          ),
                                          pw.Text(
                                            'Note totale: ${_calculateWeightedScore(seance)}',
                                            style: pw.TextStyle(font: boldFont, fontSize: 10),
                                          ),
                                        ],
                                      ),
                                      pw.SizedBox(height: 3),
                                      pw.Text(
                                        'Observation: ${seance['observation'] ?? 'Aucune'}',
                                        style: pw.TextStyle(font: font, fontSize: 10),
                                      ),
                                    ],
                                  ),
                                ),
                              pw.Container(
                                margin: const pw.EdgeInsets.only(top: 5, bottom: 5),
                                height: 1,
                                width: double.infinity,
                                color: AppColorsPdf.accentColor,
                              ),
                            ],
                          ),
                        );
                      }).toList();
                    }),
                  ],
                ),
              ),
            );
          }

          if (_seancesByMonth.isEmpty) {
            content.add(
              pw.Text(
                'Aucune séance enregistrée.',
                style: pw.TextStyle(font: font, fontSize: 12, color: PdfColors.grey),
              ),
            );
          }

          return content;
        },
      ),
    );

    return await pdf.save();
  }

  void _printFicheTechnique() async {
    try {
      final pdfData = await _generateFicheTechniquePdf();
      final fileName =
          'Fiche_Technique_${widget.adherentData['nom']}_${widget.adherentData['prenom']}_${widget.adherentData['matricule']}.pdf';
      await Printing.layoutPdf(
        onLayout: (_) => pdfData,
        name: fileName,
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erreur lors de la génération du PDF: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        flexibleSpace: Container(decoration: const BoxDecoration(gradient: AppColors.primaryGradient)),
        title: Text(
          'Fiche Technique - ${widget.adherentData['nom'] ?? ''} ${widget.adherentData['prenom'] ?? ''}',
          style: GoogleFonts.poppins(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.white,
          ),
        ),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.white, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.picture_as_pdf, color: AppColors.white, size: 20),
            onPressed: _printFicheTechnique,
            tooltip: 'Générer PDF',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.accentColor))
          : RefreshIndicator(
              onRefresh: _loadSeances,
              color: AppColors.accentColor,
              backgroundColor: AppColors.lightBackgroundColor,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCard(),
                    const SizedBox(height: 16),
                    _buildEvolutionChart(),
                    const SizedBox(height: 16),
                    if (_seancesByMonth.isEmpty)
                      Card(
                        elevation: 2,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Aucune séance enregistrée.',
                            style: GoogleFonts.poppins(
                              fontSize: 12,
                              color: AppColors.secondaryTextColor,
                            ),
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _seancesByMonth.length,
                        itemBuilder: (context, index) {
                          final month = _seancesByMonth.keys.elementAt(index);
                          final seances = _seancesByMonth[month]!;
                          final monthSummary = _calculateMonthSummary(seances);

                          return AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            margin: const EdgeInsets.symmetric(vertical: 6),
                            child: Card(
                              elevation: 3,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  gradient: AppColors.secondaryGradient,
                                  boxShadow: [
                                    BoxShadow(
                                      color: AppColors.shadowColor.withOpacity(0.2),
                                      blurRadius: 6,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: ExpansionTile(
                                  leading: CircleAvatar(
                                    backgroundColor: AppColors.accentColor.withOpacity(0.1),
                                    child: Icon(Icons.calendar_month, color: AppColors.accentColor, size: 20),
                                  ),
                                  title: Text(
                                    'Mois : $month',
                                    style: GoogleFonts.poppins(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textColor,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${seances.length} séance(s) | Notes: ${monthSummary['totalScore']} | Distance: ${monthSummary['totalDistance']} m',
                                    style: GoogleFonts.poppins(
                                      fontSize: 12,
                                      color: AppColors.secondaryTextColor,
                                    ),
                                  ),
                                  children: seances.isEmpty
                                      ? [
                                          Padding(
                                            padding: const EdgeInsets.all(12),
                                            child: Text(
                                              'Aucune séance à afficher pour ce mois.',
                                              style: GoogleFonts.poppins(
                                                fontSize: 12,
                                                color: AppColors.secondaryTextColor,
                                              ),
                                            ),
                                          ),
                                        ]
                                      : seances.map((seance) {
                                          final isPresent = seance['assiduite'] == 'Présent';
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                            child: Card(
                                              elevation: 2,
                                              shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10),
                                                side: BorderSide(
                                                  color: isPresent ? Colors.green : Colors.red,
                                                  width: 1,
                                                ),
                                              ),
                                              child: Padding(
                                                padding: const EdgeInsets.all(12),
                                                child: Column(
                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                  children: [
                                                    Row(
                                                      children: [
                                                        Icon(Icons.event, color: AppColors.accentColor, size: 18),
                                                        const SizedBox(width: 8),
                                                        Text(
                                                          'Date: ${_formatDate(seance['date'])}',
                                                          style: GoogleFonts.poppins(
                                                            fontSize: 12,
                                                            fontWeight: FontWeight.w600,
                                                            color: AppColors.textColor,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    const SizedBox(height: 8),
                                                    Row(
                                                      children: [
                                                        Icon(
                                                          Icons.check_circle,
                                                          color: isPresent ? Colors.green : Colors.red,
                                                          size: 18,
                                                        ),
                                                        const SizedBox(width: 8),
                                                        Text(
                                                          'Assiduité: ${seance['assiduite'] ?? 'N/A'}',
                                                          style: GoogleFonts.poppins(
                                                            fontSize: 12,
                                                            color: isPresent ? Colors.green : Colors.red,
                                                            fontWeight: FontWeight.w500,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    if (isPresent) ...[
                                                      const SizedBox(height: 8),
                                                      Row(
                                                        children: [
                                                          Icon(Icons.sports, color: AppColors.accentColor, size: 18),
                                                          const SizedBox(width: 8),
                                                          Text(
                                                            'Phase: ${seance['phase'] ?? 'N/A'}',
                                                            style: GoogleFonts.poppins(fontSize: 12),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Row(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          Icon(Icons.star, color: AppColors.accentColor, size: 18),
                                                          const SizedBox(width: 8),
                                                          Expanded(
                                                            child: _buildCompetenceStars(seance['competences'] ?? {}),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Row(
                                                        children: [
                                                          Icon(Icons.comment, color: AppColors.accentColor, size: 18),
                                                          const SizedBox(width: 8),
                                                          Expanded(
                                                            child: Text(
                                                              'Observation: ${seance['observation'] ?? 'Aucune'}',
                                                              style: GoogleFonts.poppins(fontSize: 12),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Row(
                                                        children: [
                                                          Icon(Icons.pool, color: AppColors.accentColor, size: 18),
                                                          const SizedBox(width: 8),
                                                          Text(
                                                            'Distance nagée: ${seance['distanceNagee'] ?? 0} m',
                                                            style: GoogleFonts.poppins(fontSize: 12),
                                                          ),
                                                        ],
                                                      ),
                                                      const SizedBox(height: 8),
                                                      Row(
                                                        children: [
                                                          Icon(Icons.score, color: AppColors.accentColor, size: 18),
                                                          const SizedBox(width: 8),
                                                          Text(
                                                            'Note: ${_calculateWeightedScore(seance)}',
                                                            style: GoogleFonts.poppins(fontSize: 12),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ],
                                                ),
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                ),
                              ),
                            ),
                          
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
    );
  }
}

class PwHeader {
  final pw.Font font;
  final pw.Font boldFont;
  final Map<String, dynamic> adherentData;

  PwHeader({
    required this.font,
    required this.boldFont,
    required this.adherentData,
  });

  pw.Widget build() {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'AQA SPORTS',
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 24,
            color: AppColorsPdf.primaryColor,
          ),
        ),
        pw.Text(
          'Fiche Technique - ${adherentData['nom'] ?? 'Inconnu'} ${adherentData['prenom'] ?? 'Inconnu'}',
          style: pw.TextStyle(
            font: boldFont,
            fontSize: 16,
            color: AppColorsPdf.textColor,
          ),
        ),
        pw.SizedBox(height: 8),
        pw.Divider(),
      ],
    );
  }
}

class AppColorsPdf {
  static final PdfColor primaryColor = PdfColor.fromHex('#003087');
  static final PdfColor textColor = PdfColor.fromHex('#000000');
  static final PdfColor accentColor = PdfColor.fromHex('#FFA500');
}

extension StringExtension on String {
  String toTitleCase() {
    return split(' ')
        .map((word) => word.isEmpty
            ? word
            : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }
}