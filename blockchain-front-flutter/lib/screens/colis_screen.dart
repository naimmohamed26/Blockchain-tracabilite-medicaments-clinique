import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/colis.dart';
import '../models/historique.dart';
import '../models/user.dart';
import 'package:intl/intl.dart';

class ColisScreen extends StatefulWidget {
  const ColisScreen({super.key});

  @override
  State<ColisScreen> createState() => _ColisScreenState();
}

class _ColisScreenState extends State<ColisScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<ColisPhysique> _colisList = [];
  ColisHistoriqueDto? _historique;
  bool _isLoading = false;
  bool _isLoadingList = true;
  String? _error;
  String? _success;
  final _identifiantController = TextEditingController();
  final _historiqueController = TextEditingController();
  final _searchController = TextEditingController();

  // Pour création/modification
  bool _showModal = false;
  ColisPhysique? _editingColis;
  final _formKey = GlobalKey<FormState>();
  final _identifiantFormController = TextEditingController();
  List<dynamic> _lots = [];
  List<Organisation> _organisations = [];
  int? _selectedLotId;
  int? _selectedOrganisationId;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _identifiantController.dispose();
    _historiqueController.dispose();
    _searchController.dispose();
    _identifiantFormController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoadingList = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      final results = await Future.wait([
        apiService.getColis(),
        apiService.getLots(),
        apiService.getOrganisations(),
      ]);
      if (mounted) {
        setState(() {
          _colisList = results[0] as List<ColisPhysique>;
          _lots = results[1] as List;
          _organisations = results[2] as List<Organisation>;
          _isLoadingList = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Erreur lors du chargement: ${e.toString()}';
          _isLoadingList = false;
        });
      }
    }
  }

  void _openCreateModal() {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final userOrgId = authProvider.user?.organisation?.id;

    setState(() {
      _editingColis = null;
      _identifiantFormController.clear();
      _selectedLotId = null;
      _selectedOrganisationId = userOrgId;
      _showModal = true;
      _error = null;
    });
  }

  void _closeModal() {
    setState(() {
      _showModal = false;
      _editingColis = null;
      _identifiantFormController.clear();
      _selectedLotId = null;
      _selectedOrganisationId = null;
      _error = null;
    });
  }

  Future<void> _saveColis() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);

      final data = <String, dynamic>{
        'identifiantColis': _identifiantFormController.text.trim(),
      };

      if (_selectedLotId != null) {
        data['lotId'] = _selectedLotId;
      }

      // Si l'utilisateur n'a pas d'organisation, utiliser celle sélectionnée
      if (authProvider.user?.organisation == null) {
        if (_selectedOrganisationId == null) {
          setState(() {
            _error = 'Veuillez sélectionner une organisation';
            _isLoading = false;
          });
          return;
        }
        data['organisationId'] = _selectedOrganisationId;
      }

      await apiService.createColis(data);
      setState(() {
        _success = 'Colis créé avec succès !';
      });

      _closeModal();
      _loadData();
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _success = null;
          });
        }
      });
    } catch (e) {
      String errorMessage = 'Erreur lors de la création';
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
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleReception() async {
    if (_identifiantController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _success = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      await apiService.receptionColis(
        _identifiantController.text.trim(),
        authProvider.user?.username ?? '',
      );
      setState(() {
        _success = 'Colis réceptionné avec succès !';
        _identifiantController.clear();
      });
      _loadData();
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _success = null;
          });
        }
      });
    } catch (e) {
      setState(() {
        _error = 'Erreur lors de la réception: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _handleSearchHistorique() async {
    if (_historiqueController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _error = null;
      _historique = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      final historique =
          await apiService.getHistorique(_historiqueController.text.trim());
      setState(() {
        _historique = historique;
      });
    } catch (e) {
      setState(() {
        _error = 'Colis introuvable: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  List<ColisPhysique> get _filteredColis {
    if (_searchController.text.isEmpty) {
      return _colisList;
    }
    final searchLower = _searchController.text.toLowerCase();
    return _colisList.where((colis) {
      return colis.identifiantColis.toLowerCase().contains(searchLower) ||
          (colis.lot?.numeroLot?.toLowerCase().contains(searchLower) ??
              false) ||
          (colis.lot?.medicament?.nom?.toLowerCase().contains(searchLower) ??
              false) ||
          (colis.proprietaireActuel?.nom?.toLowerCase().contains(searchLower) ??
              false);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Gestion des Colis'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _openCreateModal,
            tooltip: 'Créer un colis',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Actualiser',
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.list), text: 'Liste'),
            Tab(icon: Icon(Icons.inbox), text: 'Réception'),
            Tab(icon: Icon(Icons.history), text: 'Historique'),
          ],
        ),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              if (_error != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  color: Colors.red.shade50,
                  child: Row(
                    children: [
                      Icon(Icons.error_outline, color: Colors.red.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _error!,
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          setState(() {
                            _error = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              if (_success != null)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  color: Colors.green.shade50,
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _success!,
                          style: TextStyle(color: Colors.green.shade700),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        onPressed: () {
                          setState(() {
                            _success = null;
                          });
                        },
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    _buildListTab(),
                    _buildReceptionTab(),
                    _buildHistoriqueTab(),
                  ],
                ),
              ),
            ],
          ),
          if (_showModal) _buildModal(),
        ],
      ),
    );
  }

  Widget _buildListTab() {
    if (_isLoadingList) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Rechercher un colis',
              hintText: 'Identifiant, lot, médicament, organisation...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _searchController.clear();
                        });
                      },
                    )
                  : null,
              border: const OutlineInputBorder(),
              filled: true,
              fillColor: Colors.white,
            ),
            onChanged: (_) => setState(() {}),
          ),
        ),
        Expanded(
          child: _filteredColis.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.inventory_2_outlined,
                          size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 16),
                      Text(
                        _searchController.text.isEmpty
                            ? 'Aucun colis dans la base de données'
                            : 'Aucun colis trouvé',
                        style: TextStyle(color: Colors.grey.shade600),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadData,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredColis.length,
                    itemBuilder: (context, index) {
                      final colis = _filteredColis[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: InkWell(
                          onTap: () {
                            _historiqueController.text = colis.identifiantColis;
                            _tabController.animateTo(2);
                            _handleSearchHistorique();
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        colis.identifiantColis,
                                        style: const TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Chip(
                                      label: Text(
                                        colis.statut,
                                        style: const TextStyle(fontSize: 11),
                                      ),
                                      backgroundColor:
                                          _getStatusColor(colis.statut)
                                              .withOpacity(0.1),
                                      labelStyle: TextStyle(
                                        color: _getStatusColor(colis.statut),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                if (colis.lot != null) ...[
                                  Row(
                                    children: [
                                      Icon(Icons.inventory,
                                          size: 16,
                                          color: Colors.grey.shade600),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Lot: ${colis.lot!.numeroLot}',
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (colis.lot!.medicament != null) ...[
                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        Icon(Icons.medication,
                                            size: 16,
                                            color: Colors.grey.shade600),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            colis.lot!.medicament!.nom,
                                            style: TextStyle(
                                              color: Colors.grey.shade700,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                                if (colis.proprietaireActuel != null) ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(Icons.business,
                                          size: 16,
                                          color: Colors.grey.shade600),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          colis.proprietaireActuel!.nom,
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (colis.dateEmballage != null) ...[
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(Icons.calendar_today,
                                          size: 16,
                                          color: Colors.grey.shade600),
                                      const SizedBox(width: 8),
                                      Text(
                                        'Emballé le: ${DateFormat('dd/MM/yyyy').format(DateTime.parse(colis.dateEmballage!))}',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildReceptionTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                Icons.qr_code_scanner,
                size: 64,
                color: Colors.blue.shade600,
              ),
              const SizedBox(height: 16),
              const Text(
                'Réceptionner un colis',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Scannez ou entrez l\'identifiant du colis à réceptionner',
                style: TextStyle(
                  color: Colors.grey.shade600,
                  fontSize: 14,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              TextField(
                controller: _identifiantController,
                decoration: const InputDecoration(
                  labelText: "Identifiant du colis *",
                  hintText: "Ex: COLIS-2024-001",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.qr_code),
                ),
                textCapitalization: TextCapitalization.characters,
                onSubmitted: (_) => _handleReception(),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _isLoading ? null : _handleReception,
                  icon: _isLoading
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Icon(Icons.check_circle),
                  label: const Text('Enregistrer la réception'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    backgroundColor: Colors.blue.shade600,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue.shade700),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Si le colis n\'existe pas, il sera créé automatiquement lors de la réception.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blue.shade700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoriqueTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _historiqueController,
                      decoration: const InputDecoration(
                        labelText: "Identifiant du colis",
                        hintText: "Ex: COLIS-2024-001",
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.search),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      onSubmitted: (_) => _handleSearchHistorique(),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton.icon(
                    onPressed: _isLoading ? null : _handleSearchHistorique,
                    icon: const Icon(Icons.search),
                    label: const Text('Rechercher'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue.shade600,
                      foregroundColor: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(child: CircularProgressIndicator()),
            )
          else if (_historique != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            _historique!.colis.identifiantColis,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Chip(
                          label: Text(_historique!.colis.statut),
                          backgroundColor:
                              _getStatusColor(_historique!.colis.statut)
                                  .withOpacity(0.1),
                          labelStyle: TextStyle(
                            color: _getStatusColor(_historique!.colis.statut),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 8),
                    Text(
                      'Chronologie des événements (${_historique!.evenements.length})',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ..._historique!.evenements.asMap().entries.map((entry) {
                      final index = entry.key;
                      final event = entry.value;
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        color: Colors.grey.shade50,
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Colors.blue.shade100,
                            child: Text(
                              '${index + 1}',
                              style: TextStyle(color: Colors.blue.shade700),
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
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey.shade600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                DateFormat('dd/MM/yyyy HH:mm:ss').format(
                                  DateTime.parse(event.dateEvenement),
                                ),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey.shade500,
                                ),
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
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildModal() {
    return Container(
      color: Colors.black54,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(24),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Créer un nouveau colis',
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: _closeModal,
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    if (_error != null)
                      Container(
                        padding: const EdgeInsets.all(8),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          _error!,
                          style: TextStyle(color: Colors.red.shade700),
                        ),
                      ),
                    TextFormField(
                      controller: _identifiantFormController,
                      decoration: const InputDecoration(
                        labelText: 'Identifiant du colis *',
                        hintText: 'Ex: COLIS-2024-001',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.qr_code),
                      ),
                      textCapitalization: TextCapitalization.characters,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'L\'identifiant est requis';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: _selectedLotId,
                      decoration: const InputDecoration(
                        labelText: 'Lot (optionnel)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.inventory),
                      ),
                      items: _lots.map((lot) {
                        return DropdownMenuItem<int>(
                          value: lot['id'] as int,
                          child: Text(
                            '${lot['numeroLot'] ?? ''}${lot['medicament'] != null ? ' - ${lot['medicament']['nom']}' : ''}',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedLotId = value;
                        });
                      },
                    ),
                    Consumer<AuthProvider>(
                      builder: (context, authProvider, _) {
                        final userOrg = authProvider.user?.organisation;

                        // Afficher le sélecteur d'organisation seulement si l'utilisateur n'a pas d'organisation
                        if (userOrg == null) {
                          if (_organisations.isEmpty) {
                            return Column(
                              children: [
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.orange.shade50,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                        color: Colors.orange.shade200),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(Icons.warning,
                                          color: Colors.orange.shade700,
                                          size: 20),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Aucune organisation disponible. Veuillez créer une organisation d\'abord.',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.orange.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            );
                          }

                          return Column(
                            children: [
                              const SizedBox(height: 16),
                              DropdownButtonFormField<int>(
                                value: _selectedOrganisationId,
                                decoration: const InputDecoration(
                                  labelText: 'Organisation *',
                                  border: OutlineInputBorder(),
                                  prefixIcon: Icon(Icons.business),
                                  helperText:
                                      'Votre compte n\'a pas d\'organisation associée',
                                ),
                                items: _organisations.map((org) {
                                  return DropdownMenuItem<int>(
                                    value: org.id,
                                    child: Text(org.nom),
                                  );
                                }).toList(),
                                onChanged: (value) {
                                  setState(() {
                                    _selectedOrganisationId = value;
                                  });
                                },
                                validator: (value) {
                                  if (value == null) {
                                    return 'Veuillez sélectionner une organisation';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _isLoading ? null : _closeModal,
                          child: const Text('Annuler'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _isLoading ? null : _saveColis,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue.shade600,
                            foregroundColor: Colors.white,
                          ),
                          child: _isLoading
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white),
                                  ),
                                )
                              : const Text('Créer'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String statut) {
    switch (statut.toUpperCase()) {
      case 'STOCKE':
      case 'STOCKED':
        return Colors.green;
      case 'EN_TRANSIT':
      case 'IN_TRANSIT':
        return Colors.orange;
      case 'RECU':
      case 'RECEIVED':
        return Colors.blue;
      case 'CREE':
      case 'CREATED':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }
}
