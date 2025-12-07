import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/colis.dart';

class MedicamentsScreen extends StatefulWidget {
  const MedicamentsScreen({super.key});

  @override
  State<MedicamentsScreen> createState() => _MedicamentsScreenState();
}

class _MedicamentsScreenState extends State<MedicamentsScreen> {
  List<MedicamentInfo> _medicaments = [];
  bool _isLoading = true;
  bool _isSaving = false;
  String? _error;
  String? _success;
  bool _showModal = false;
  MedicamentInfo? _editingMed;
  final _formKey = GlobalKey<FormState>();
  final _nomController = TextEditingController();
  final _codeGTINController = TextEditingController();
  final _fabricantController = TextEditingController();
  final _descriptionController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadMedicaments();
  }

  @override
  void dispose() {
    _nomController.dispose();
    _codeGTINController.dispose();
    _fabricantController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadMedicaments() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      final meds = await apiService.getMedicaments();
      if (mounted) {
        setState(() {
          _medicaments = meds;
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

  void _openModal({MedicamentInfo? med}) {
    setState(() {
      _editingMed = med;
      _nomController.text = med?.nom ?? '';
      _codeGTINController.text = med?.codeGTIN ?? '';
      _fabricantController.text = '';
      _descriptionController.text = '';
      _showModal = true;
      _error = null;
    });
  }

  void _closeModal() {
    setState(() {
      _showModal = false;
      _editingMed = null;
      _nomController.clear();
      _codeGTINController.clear();
      _fabricantController.clear();
      _descriptionController.clear();
      _error = null;
    });
  }

  Future<void> _saveMedicament() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);

      final data = {
        'nom': _nomController.text.trim(),
        'codeGTIN': _codeGTINController.text.trim().isEmpty
            ? null
            : _codeGTINController.text.trim(),
        'fabricant': _fabricantController.text.trim().isEmpty
            ? null
            : _fabricantController.text.trim(),
        'description': _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
      };

      if (_editingMed != null) {
        await apiService.updateMedicament(_editingMed!.id, data);
        setState(() {
          _success = 'Médicament modifié avec succès !';
        });
      } else {
        await apiService.createMedicament(data);
        setState(() {
          _success = 'Médicament créé avec succès !';
        });
      }

      _closeModal();
      _loadMedicaments();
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

  Future<void> _deleteMedicament(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content:
            const Text('Êtes-vous sûr de vouloir supprimer ce médicament ?'),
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
      await apiService.deleteMedicament(id);
      _loadMedicaments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Médicament supprimé avec succès')),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Médicaments'),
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
            onPressed: _loadMedicaments,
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
                    : _medicaments.isEmpty
                        ? const Center(child: Text('Aucun médicament'))
                        : RefreshIndicator(
                            onRefresh: _loadMedicaments,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: _medicaments.length,
                              itemBuilder: (context, index) {
                                final med = _medicaments[index];
                                return Card(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  child: ListTile(
                                    leading: CircleAvatar(
                                      backgroundColor: Colors.purple.shade100,
                                      child: Icon(Icons.medication,
                                          color: Colors.purple.shade700),
                                    ),
                                    title: Text(med.nom),
                                    subtitle: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        if (med.codeGTIN != null)
                                          Text('Code GTIN: ${med.codeGTIN}'),
                                      ],
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          icon: const Icon(Icons.edit,
                                              color: Colors.blue),
                                          onPressed: () => _openModal(med: med),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete,
                                              color: Colors.red),
                                          onPressed: () =>
                                              _deleteMedicament(med.id),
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
                      _editingMed != null
                          ? 'Modifier le médicament'
                          : 'Nouveau médicament',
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
                      controller: _nomController,
                      decoration: const InputDecoration(
                        labelText: 'Nom *',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Le nom est requis';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _codeGTINController,
                      decoration: const InputDecoration(
                        labelText: 'Code GTIN / Code-barres',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _fabricantController,
                      decoration: const InputDecoration(
                        labelText: 'Fabricant',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 3,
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
                          onPressed: _isSaving ? null : _saveMedicament,
                          child: _isSaving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child:
                                      CircularProgressIndicator(strokeWidth: 2),
                                )
                              : Text(
                                  _editingMed != null ? 'Modifier' : 'Créer'),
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
