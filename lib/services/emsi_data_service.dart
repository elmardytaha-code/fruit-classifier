import 'dart:convert';
import 'package:flutter/services.dart';

/// Service pour charger et gérer les données EMSI depuis le dataset JSON
class EmsiDataService {
  static EmsiDataService? _instance;
  Map<String, dynamic>? _data;
  String? _knowledgeBase;

  EmsiDataService._();

  static EmsiDataService get instance {
    _instance ??= EmsiDataService._();
    return _instance!;
  }

  /// Charge le dataset JSON depuis les assets
  Future<void> loadData() async {
    if (_data != null) return;

    final jsonString = await rootBundle.loadString('assets/data/emsi_dataset.json');
    _data = jsonDecode(jsonString);
    _buildKnowledgeBase();
  }

  /// Construit la base de connaissances textuelle pour le prompt
  void _buildKnowledgeBase() {
    if (_data == null) return;

    final buffer = StringBuffer();
    buffer.writeln('=== BASE DE CONNAISSANCES EMSI ===\n');

    // Informations générales
    final ecole = _data!['ecole'] as Map<String, dynamic>;
    buffer.writeln('## ${ecole['nom']}');
    buffer.writeln('- ${ecole['slogan']}');
    buffer.writeln('- ${ecole['description']}');
    buffer.writeln('- Site web: ${ecole['site_web']}');
    buffer.writeln('- Année de création: ${ecole['annee_creation']}');
    buffer.writeln('- Nombre de campus: ${ecole['nombre_campus']}');
    buffer.writeln('- ${ecole['nombre_laureats']}\n');

    // Filières
    buffer.writeln('## FILIÈRES ET FORMATIONS');
    final filieres = _data!['filieres'] as List;
    for (var filiere in filieres) {
      buffer.writeln('### ${filiere['nom']} (${filiere['code']})');
      buffer.writeln('- Durée: ${filiere['duree']}');
      buffer.writeln('- ${filiere['description']}');
      buffer.writeln('- Débouchés: ${(filiere['debouches'] as List).join(', ')}\n');
    }

    // Frais de scolarité
    buffer.writeln('## FRAIS DE SCOLARITÉ');
    final frais = _data!['frais_scolarite'] as Map<String, dynamic>;
    buffer.writeln('${frais['description']}');
    final cyclePrep = frais['cycle_preparatoire'] as Map<String, dynamic>;
    buffer.writeln('### Cycle Préparatoire (${cyclePrep['duree']})');
    buffer.writeln('- Frais annuels: ${cyclePrep['frais_annuels']}');
    buffer.writeln('- Frais d\'inscription: ${cyclePrep['frais_inscription']}');
    final cycleIng = frais['cycle_ingenieur'] as Map<String, dynamic>;
    buffer.writeln('### Cycle Ingénieur (${cycleIng['duree']})');
    buffer.writeln('- Frais annuels: ${cycleIng['frais_annuels']}');
    buffer.writeln('### Modalités de paiement');
    for (var modalite in frais['modalites_paiement'] as List) {
      buffer.writeln('- $modalite');
    }
    buffer.writeln('- ${frais['bourses']}\n');

    // Admission
    buffer.writeln('## ADMISSION');
    final admission = _data!['admission'] as Map<String, dynamic>;
    final conditions = admission['conditions'] as Map<String, dynamic>;
    buffer.writeln('### Conditions d\'admission');
    buffer.writeln('- Bac requis: ${(conditions['bac_requis'] as List).join(', ')}');
    buffer.writeln('- Note minimale: ${conditions['note_minimale']}');
    buffer.writeln('- Âge limite: ${conditions['age_limite']}');
    buffer.writeln('### Processus d\'admission');
    for (var etape in admission['processus'] as List) {
      buffer.writeln('$etape');
    }
    buffer.writeln('### Documents requis');
    for (var doc in admission['documents_requis'] as List) {
      buffer.writeln('- $doc');
    }
    final passerelles = admission['passerelles'] as Map<String, dynamic>;
    buffer.writeln('### Passerelles');
    buffer.writeln('- ${passerelles['description']}');
    buffer.writeln('- Profils acceptés: ${(passerelles['profils_acceptes'] as List).join(', ')}');
    buffer.writeln('- ${passerelles['conditions']}\n');

    // Calendrier
    buffer.writeln('## CALENDRIER ACADÉMIQUE 2024-2025');
    final calendrier = _data!['calendrier_academique']['annee_2024_2025'] as Map<String, dynamic>;
    buffer.writeln('- Rentrée: ${calendrier['rentree']}');
    final sem1 = calendrier['semestre_1'] as Map<String, dynamic>;
    buffer.writeln('### Semestre 1: ${sem1['debut']} - ${sem1['fin_cours']} (Examens: ${sem1['examens']})');
    final sem2 = calendrier['semestre_2'] as Map<String, dynamic>;
    buffer.writeln('### Semestre 2: ${sem2['debut']} - ${sem2['fin_cours']} (Examens: ${sem2['examens']})');
    final vacances = calendrier['vacances'] as Map<String, dynamic>;
    buffer.writeln('### Vacances');
    buffer.writeln('- Toussaint: ${vacances['toussaint']}');
    buffer.writeln('- Hiver: ${vacances['hiver']}');
    buffer.writeln('- Printemps: ${vacances['printemps']}');
    buffer.writeln('- Été: ${vacances['ete']}');
    final stages = calendrier['stages'] as Map<String, dynamic>;
    buffer.writeln('### Stages');
    buffer.writeln('- 1ère année: ${stages['stage_1ere_annee']}');
    buffer.writeln('- 2ème année: ${stages['stage_2eme_annee']}');
    buffer.writeln('- 4ème année: ${stages['stage_4eme_annee']}');
    buffer.writeln('- PFE: ${stages['pfe']}\n');

    // Campus
    buffer.writeln('## CAMPUS (${ecole['nombre_campus']} au total)');
    final campus = _data!['campus'] as List;
    for (var ville in campus) {
      buffer.writeln('### ${ville['ville']}');
      for (var site in ville['sites'] as List) {
        buffer.writeln('- ${site['nom']} | Tél: ${site['tel']} | Email: ${site['email']}');
      }
    }
    buffer.writeln('');

    // Infrastructures
    buffer.writeln('## INFRASTRUCTURES ET LABORATOIRES');
    final infra = _data!['infrastructures'] as Map<String, dynamic>;
    for (var lab in infra['laboratoires'] as List) {
      buffer.writeln('- ${lab['nom']}: ${lab['description']}');
    }
    buffer.writeln('### Équipements');
    for (var equip in infra['equipements'] as List) {
      buffer.writeln('- $equip');
    }
    buffer.writeln('');

    // Vie étudiante
    buffer.writeln('## VIE ÉTUDIANTE');
    final vie = _data!['vie_etudiante'] as Map<String, dynamic>;
    buffer.writeln('### Clubs: ${(vie['clubs'] as List).join(', ')}');
    buffer.writeln('### Activités: ${(vie['activites'] as List).join(', ')}');
    buffer.writeln('### Partenariats: ${(vie['partenariats'] as List).join(', ')}\n');

    // FAQ
    buffer.writeln('## FAQ');
    final faq = _data!['faq'] as List;
    for (var item in faq) {
      buffer.writeln('Q: ${item['question']}');
      buffer.writeln('R: ${item['reponse']}\n');
    }

    buffer.writeln('=== FIN DES DONNÉES EMSI ===');
    _knowledgeBase = buffer.toString();
  }

  /// Retourne la base de connaissances formatée pour le prompt
  String get knowledgeBase => _knowledgeBase ?? '';

  /// Retourne les données brutes
  Map<String, dynamic>? get data => _data;

  /// Recherche dans les filières
  List<Map<String, dynamic>> searchFilieres(String query) {
    if (_data == null) return [];
    final filieres = _data!['filieres'] as List;
    return filieres
        .where((f) =>
            f['nom'].toString().toLowerCase().contains(query.toLowerCase()) ||
            f['code'].toString().toLowerCase().contains(query.toLowerCase()))
        .cast<Map<String, dynamic>>()
        .toList();
  }

  /// Retourne les campus par ville
  List<Map<String, dynamic>> getCampusByVille(String ville) {
    if (_data == null) return [];
    final campus = _data!['campus'] as List;
    final villeData = campus.where(
        (c) => c['ville'].toString().toLowerCase() == ville.toLowerCase());
    if (villeData.isEmpty) return [];
    return (villeData.first['sites'] as List).cast<Map<String, dynamic>>();
  }
}
