import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/transfert.dart';
import '../models/user.dart';
import 'package:intl/intl.dart';

class TransfertsScreen extends StatefulWidget {
  const TransfertsScreen({super.key});

  @override
  State<TransfertsScreen> createState() => _TransfertsScreenState();
}

class _TransfertsScreenState extends State<TransfertsScreen> {
  List<DemandeTransfert> _transferts = [];
  List<Organisation> _organisations = [];
  bool _isLoading = true;
  bool _isCreating = false;
  String? _error;
  String? _success;
  int? _selectedOrgId;
  final _colisController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _colisController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      final results = await Future.wait([
        apiService.getTransferts(),
        apiService.getOrganisations(),
      ]);
      if (mounted) {
        setState(() {
          _transferts = results[0] as List<DemandeTransfert>;
          _organisations = results[1] as List<Organisation>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Erreur lors du chargement';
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
          _isLoading = false;
        });
        // Effacer l'erreur après 5 secondes
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted) {
            setState(() {
              _error = null;
            });
          }
        });
      }
    }
  }

  Future<void> _createTransfert() async {
    if (_selectedOrgId == null || _colisController.text.trim().isEmpty) return;

    if (!mounted) return;
    setState(() {
      _isCreating = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      final colisList = _colisController.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();

      await apiService.createTransfert({
        'username': authProvider.user?.username ?? '',
        'orgDestinationId': _selectedOrgId,
        'identifiantsColis': colisList,
      });

      if (mounted) {
        Navigator.of(context).pop(); // Fermer la modal
        setState(() {
          _success = 'Demande de transfert créée avec succès !';
          _selectedOrgId = null;
          _colisController.clear();
        });
        _loadData();
        // Effacer le message de succès après 3 secondes
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _success = null;
            });
          }
        });
      }
    } catch (e) {
      if (mounted) {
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
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  Future<void> _approveTransfert(int id) async {
    if (!mounted) return;
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      await apiService.approveTransfert(id, authProvider.user?.username ?? '');
      if (mounted) {
        setState(() {
          _success = 'Transfert approuvé !';
          _error = null;
        });
        _loadData();
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _success = null;
            });
          }
        });
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Erreur lors de l\'approbation';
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
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted) {
            setState(() {
              _error = null;
            });
          }
        });
      }
    }
  }

  Future<void> _cancelTransfert(int id) async {
    if (!mounted) return;
    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      await apiService.cancelTransfert(id, authProvider.user?.username ?? '');
      if (mounted) {
        setState(() {
          _success = 'Transfert annulé !';
          _error = null;
        });
        _loadData();
        Future.delayed(const Duration(seconds: 3), () {
          if (mounted) {
            setState(() {
              _success = null;
            });
          }
        });
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Erreur lors de l\'annulation';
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
        Future.delayed(const Duration(seconds: 5), () {
          if (mounted) {
            setState(() {
              _error = null;
            });
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Transferts'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showCreateModal(),
          ),
        ],
      ),
      body: Column(
        children: [
          if (_error != null) _buildMessage(_error!, Colors.red),
          if (_success != null) _buildMessage(_success!, Colors.green),
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _transferts.isEmpty
                    ? const Center(child: Text('Aucun transfert'))
                    : RefreshIndicator(
                        onRefresh: _loadData,
                        child: ListView.builder(
                          padding: const EdgeInsets.all(16),
                          itemCount: _transferts.length,
                          itemBuilder: (context, index) {
                            final transfert = _transferts[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                title: Text('Transfert #${transfert.id}'),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${transfert.organisationSource.nom} → ${transfert.organisationDestination.nom}',
                                    ),
                                    Text(
                                      '${transfert.colis.length} colis • ${DateFormat('dd/MM/yyyy').format(DateTime.parse(transfert.dateCreation))}',
                                      style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600),
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Chip(
                                      label: Text(transfert.statut),
                                      backgroundColor:
                                          _getStatusColor(transfert.statut)
                                              .withOpacity(0.1),
                                      labelStyle: TextStyle(
                                        color:
                                            _getStatusColor(transfert.statut),
                                        fontSize: 11,
                                      ),
                                    ),
                                    if (transfert.statut == 'EN_ATTENTE') ...[
                                      const SizedBox(width: 8),
                                      IconButton(
                                        icon: const Icon(Icons.check,
                                            color: Colors.green),
                                        onPressed: () =>
                                            _approveTransfert(transfert.id),
                                      ),
                                      IconButton(
                                        icon: const Icon(Icons.close,
                                            color: Colors.red),
                                        onPressed: () =>
                                            _cancelTransfert(transfert.id),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showCreateModal(),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showCreateModal() {
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => AlertDialog(
          title: const Text('Nouveau transfert'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_error != null)
                  Container(
                    padding: const EdgeInsets.all(8),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.red.shade200),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.error_outline,
                            color: Colors.red.shade700, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            _error!,
                            style: TextStyle(
                                color: Colors.red.shade700, fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                  ),
                DropdownButtonFormField<int>(
                  value: _selectedOrgId,
                  decoration: const InputDecoration(
                    labelText: 'Organisation de destination',
                    border: OutlineInputBorder(),
                  ),
                  items: _organisations.map((org) {
                    return DropdownMenuItem<int>(
                      value: org.id,
                      child: Text(org.nom),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setModalState(() {
                      _selectedOrgId = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _colisController,
                  decoration: const InputDecoration(
                    labelText:
                        'Identifiants des colis (séparés par des virgules)',
                    border: OutlineInputBorder(),
                    hintText: 'COLIS001, COLIS002, COLIS003',
                  ),
                  maxLines: 4,
                  onChanged: (_) => setModalState(() {}),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: _isCreating
                  ? null
                  : () {
                      Navigator.of(context).pop();
                      setState(() {
                        _selectedOrgId = null;
                        _colisController.clear();
                        _error = null;
                      });
                    },
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: _isCreating ||
                      _selectedOrgId == null ||
                      _colisController.text.trim().isEmpty
                  ? null
                  : _createTransfert,
              child: _isCreating
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Créer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessage(String message, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      color: color.withOpacity(0.1),
      child: Row(
        children: [
          Icon(
            color == Colors.red ? Icons.error_outline : Icons.check_circle,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: color, fontWeight: FontWeight.w500),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            color: color,
            onPressed: () {
              setState(() {
                if (color == Colors.red) {
                  _error = null;
                } else {
                  _success = null;
                }
              });
            },
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String statut) {
    switch (statut) {
      case 'APPROUVE':
        return Colors.green;
      case 'EN_ATTENTE':
        return Colors.orange;
      default:
        return Colors.red;
    }
  }
}
