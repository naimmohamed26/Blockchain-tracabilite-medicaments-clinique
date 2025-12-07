import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/colis.dart';
import '../models/historique.dart';
import 'package:intl/intl.dart';

class EvenementsScreen extends StatefulWidget {
  const EvenementsScreen({super.key});

  @override
  State<EvenementsScreen> createState() => _EvenementsScreenState();
}

class _EvenementsScreenState extends State<EvenementsScreen> {
  List<ColisPhysique> _colisList = [];
  Map<String, ColisHistoriqueDto> _historiques = {};
  String? _selectedColisId;
  bool _isLoading = false;
  bool _isLoadingList = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadColisList();
  }

  Future<void> _loadColisList() async {
    if (!mounted) return;
    setState(() {
      _isLoadingList = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      final colis = await apiService.getColis();
      if (mounted) {
        setState(() {
          _colisList = colis;
          _isLoadingList = false;
        });
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Erreur lors du chargement des colis';
        if (e is DioException) {
          if (e.response != null) {
            final errorData = e.response!.data;
            if (errorData is Map && errorData.containsKey('error')) {
              errorMessage = errorData['error'].toString();
            } else {
              errorMessage = 'Erreur serveur: ${e.response!.statusCode}';
            }
          } else {
            errorMessage = 'Erreur de connexion au serveur';
          }
        } else {
          errorMessage = e.toString();
        }
        setState(() {
          _error = errorMessage;
          _isLoadingList = false;
        });
      }
    }
  }

  Future<void> _loadHistorique(String identifiant) async {
    if (_historiques.containsKey(identifiant)) {
      if (mounted) {
        setState(() {
          _selectedColisId = identifiant;
        });
      }
      return;
    }

    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      final historique = await apiService.getHistorique(identifiant);
      if (mounted) {
        setState(() {
          _historiques[identifiant] = historique;
          _selectedColisId = identifiant;
        });
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Erreur lors du chargement de l\'historique';
        if (e is DioException) {
          if (e.response != null) {
            final errorData = e.response!.data;
            if (errorData is Map && errorData.containsKey('error')) {
              errorMessage = errorData['error'].toString();
            } else {
              errorMessage = 'Erreur serveur: ${e.response!.statusCode}';
            }
          } else {
            errorMessage = 'Erreur de connexion au serveur';
          }
        } else {
          errorMessage = e.toString();
        }
        setState(() {
          _error = errorMessage;
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  int get _totalEvenements {
    return _historiques.values.fold(0, (sum, h) => sum + h.evenements.length);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Événements Blockchain'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadColisList,
          ),
        ],
      ),
      body: _error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadColisList,
                    child: const Text('Réessayer'),
                  ),
                ],
              ),
            )
          : Row(
              children: [
                // Sidebar avec liste des colis
                Container(
                  width: 300,
                  color: Colors.white,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(color: Colors.grey.shade200),
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Colis',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              '${_colisList.length}',
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: _isLoadingList
                            ? const Center(child: CircularProgressIndicator())
                            : _colisList.isEmpty
                                ? const Center(
                                    child: Text('Aucun colis disponible'))
                                : ListView.builder(
                                    itemCount: _colisList.length,
                                    itemBuilder: (context, index) {
                                      final colis = _colisList[index];
                                      final isSelected = _selectedColisId ==
                                          colis.identifiantColis;
                                      return InkWell(
                                        onTap: () => _loadHistorique(
                                            colis.identifiantColis),
                                        child: Container(
                                          padding: const EdgeInsets.all(12),
                                          decoration: BoxDecoration(
                                            color: isSelected
                                                ? Colors.blue.shade50
                                                : Colors.transparent,
                                            border: Border(
                                              left: BorderSide(
                                                color: isSelected
                                                    ? Colors.blue
                                                    : Colors.transparent,
                                                width: 3,
                                              ),
                                            ),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                colis.identifiantColis,
                                                style: TextStyle(
                                                  fontWeight: isSelected
                                                      ? FontWeight.bold
                                                      : FontWeight.normal,
                                                ),
                                              ),
                                              if (colis.lot != null)
                                                Text(
                                                  colis.lot!.medicament?.nom ??
                                                      '',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: Colors.grey.shade600,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                      ),
                    ],
                  ),
                ),
                // Zone principale avec événements
                Expanded(
                  child: _selectedColisId == null
                      ? const Center(
                          child: Text(
                              'Sélectionnez un colis pour voir ses événements'),
                        )
                      : _isLoading
                          ? const Center(child: CircularProgressIndicator())
                          : _buildEvenementsView(),
                ),
              ],
            ),
    );
  }

  Widget _buildEvenementsView() {
    final historique = _historiques[_selectedColisId];
    if (historique == null) {
      return const Center(child: Text('Aucun historique disponible'));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Colis: ${historique.colis.identifiantColis}',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text('Statut: ${historique.colis.statut}'),
                  if (historique.colis.proprietaireActuel != null)
                    Text(
                        'Organisation: ${historique.colis.proprietaireActuel!.nom}'),
                  const SizedBox(height: 16),
                  Text(
                    'Total: ${historique.evenements.length} événement(s)',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Chronologie des événements',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          ...historique.evenements.asMap().entries.map((entry) {
            final index = entry.key;
            final event = entry.value;
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: Colors.blue.shade100,
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(color: Colors.blue),
                  ),
                ),
                title: Text(
                  event.typeEvenement,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 4),
                    Text('${event.organisation.nom}'),
                    Text(
                      'Par: ${event.utilisateur.nomComplet}',
                      style:
                          TextStyle(fontSize: 12, color: Colors.grey.shade600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      DateFormat('dd/MM/yyyy HH:mm:ss')
                          .format(DateTime.parse(event.dateEvenement)),
                      style:
                          TextStyle(fontSize: 11, color: Colors.grey.shade500),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Hash: ${event.hashEvenement.substring(0, 30)}...',
                      style: const TextStyle(
                        fontSize: 10,
                        fontFamily: 'monospace',
                        color: Colors.grey,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
