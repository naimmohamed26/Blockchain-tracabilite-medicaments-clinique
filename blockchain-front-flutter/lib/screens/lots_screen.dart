import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/colis.dart';
import 'package:intl/intl.dart';

class LotsScreen extends StatefulWidget {
  const LotsScreen({super.key});

  @override
  State<LotsScreen> createState() => _LotsScreenState();
}

class _LotsScreenState extends State<LotsScreen> {
  List<dynamic> _lots = [];
  List<MedicamentInfo> _medicaments = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;
  String? _success;
  bool _showModal = false;
  dynamic _editingLot;
  final _formKey = GlobalKey<FormState>();
  final _numeroLotController = TextEditingController();
  int? _selectedMedicamentId;
  final _quantiteController = TextEditingController();
  DateTime? _dateFabrication;
  DateTime? _datePeremption;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  @override
  void dispose() {
    _numeroLotController.dispose();
    _quantiteController.dispose();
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
        apiService.getLots(),
        apiService.getMedicaments(),
      ]);
      if (mounted) {
        setState(() {
          _lots = results[0] as List;
          _medicaments = results[1] as List<MedicamentInfo>;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Erreur lors du chargement: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  void _openModal({dynamic lot}) {
    setState(() {
      _editingLot = lot;
      _numeroLotController.text = lot?['numeroLot'] ?? '';
      _selectedMedicamentId = lot?['medicament']?['id'];
      _quantiteController.text = lot?['quantite']?.toString() ?? '';
      if (lot?['dateFabrication'] != null) {
        _dateFabrication = DateTime.parse(lot['dateFabrication']);
      }
      if (lot?['datePeremption'] != null) {
        _datePeremption = DateTime.parse(lot['datePeremption']);
      }
      _showModal = true;
      _error = null;
    });
  }

  void _closeModal() {
    setState(() {
      _showModal = false;
      _editingLot = null;
      _numeroLotController.clear();
      _selectedMedicamentId = null;
      _quantiteController.clear();
      _dateFabrication = null;
      _datePeremption = null;
      _error = null;
    });
  }

  Future<void> _saveLot() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);

      final data = {
        'numeroLot': _numeroLotController.text.trim(),
        'medicamentId': _selectedMedicamentId,
        'quantite': int.tryParse(_quantiteController.text.trim()) ?? 0,
        if (_dateFabrication != null)
          'dateFabrication': _dateFabrication!.toIso8601String().split('T')[0],
        if (_datePeremption != null)
          'datePeremption': _datePeremption!.toIso8601String().split('T')[0],
      };

      if (_editingLot != null) {
        await apiService.updateLot(_editingLot['id'], data);
        setState(() {
          _success = 'Lot modifié avec succès !';
        });
      } else {
        await apiService.createLot(data);
        setState(() {
          _success = 'Lot créé avec succès !';
        });
      }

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
      setState(() {
        _error = 'Erreur lors de la sauvegarde: ${e.toString()}';
      });
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  Future<void> _deleteLot(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: const Text('Êtes-vous sûr de vouloir supprimer ce lot ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      await apiService.deleteLot(id);
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lot supprimé avec succès')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: ${e.toString()}')),
        );
      }
    }
  }

  Future<void> _selectDate(BuildContext context, bool isFabrication) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isFabrication
          ? (_dateFabrication ?? DateTime.now())
          : (_datePeremption ?? DateTime.now()),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        if (isFabrication) {
          _dateFabrication = picked;
        } else {
          _datePeremption = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Lots'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _openModal(),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
          ),
        ],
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
                    ],
                  ),
                ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _lots.isEmpty
                        ? const Center(child: Text('Aucun lot'))
                        : RefreshIndicator(
                            onRefresh: _loadData,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _lots.length,
                              itemBuilder: (context, index) {
                                final lot = _lots[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.orange.shade100,
                                      child: Icon(Icons.inventory,
                                          color: Colors.orange.shade700),
                                    ),
                                    title: Text(lot['numeroLot'] ?? ''),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (lot['medicament'] != null)
                                          Text(
                                              'Médicament: ${lot['medicament']['nom']}'),
                                        Text(
                                            'Quantité: ${lot['quantite'] ?? 0}'),
                                        if (lot['dateFabrication'] != null)
                                          Text(
                                            'Fab: ${DateFormat('dd/MM/yyyy').format(DateTime.parse(lot['dateFabrication']))}',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade600),
                                          ),
                                        if (lot['datePeremption'] != null)
                                          Text(
                                            'Péremption: ${DateFormat('dd/MM/yyyy').format(DateTime.parse(lot['datePeremption']))}',
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey.shade600),
                                          ),
                                      ],
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit,
                                              color: Colors.blue),
                                          onPressed: () => _openModal(lot: lot),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.red),
                                          onPressed: () =>
                                              _deleteLot(lot['id']),
                                        ),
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
          if (_showModal) _buildModal(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openModal(),
        child: const Icon(Icons.add),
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
                    Text(
                      _editingLot != null ? 'Modifier le lot' : 'Nouveau lot',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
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
                      controller: _numeroLotController,
                      decoration: const InputDecoration(
                        labelText: 'Numéro de lot *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Le numéro de lot est requis';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<int>(
                      value: _selectedMedicamentId,
                      decoration: const InputDecoration(
                        labelText: 'Médicament *',
                        border: OutlineInputBorder(),
                      ),
                      items: _medicaments.map((med) {
                        return DropdownMenuItem<int>(
                          value: med.id,
                          child: Text(med.nom),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedMedicamentId = value;
                        });
                      },
                      validator: (value) {
                        if (value == null) {
                          return 'Le médicament est requis';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _quantiteController,
                      decoration: const InputDecoration(
                        labelText: 'Quantité *',
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'La quantité est requise';
                        }
                        if (int.tryParse(value.trim()) == null) {
                          return 'Veuillez entrer un nombre valide';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () => _selectDate(context, true),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date de fabrication',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          _dateFabrication != null
                              ? DateFormat('dd/MM/yyyy')
                                  .format(_dateFabrication!)
                              : 'Sélectionner une date',
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () => _selectDate(context, false),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Date de péremption',
                          border: OutlineInputBorder(),
                          suffixIcon: Icon(Icons.calendar_today),
                        ),
                        child: Text(
                          _datePeremption != null
                              ? DateFormat('dd/MM/yyyy')
                                  .format(_datePeremption!)
                              : 'Sélectionner une date',
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: _isSaving ? null : _closeModal,
                          child: const Text('Annuler'),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: _isSaving ? null : _saveLot,
                          child: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(
                                  _editingLot != null ? 'Modifier' : 'Créer'),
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
}
