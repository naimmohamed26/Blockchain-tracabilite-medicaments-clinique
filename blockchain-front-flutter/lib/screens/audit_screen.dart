import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dio/dio.dart';
import '../providers/auth_provider.dart';
import '../services/api_service.dart';
import '../models/audit.dart';

class AuditScreen extends StatefulWidget {
  const AuditScreen({super.key});

  @override
  State<AuditScreen> createState() => _AuditScreenState();
}

class _AuditScreenState extends State<AuditScreen> {
  final _identifiantController = TextEditingController();
  AuditResultDto? _auditResult;
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _identifiantController.dispose();
    super.dispose();
  }

  Future<void> _handleAudit() async {
    if (_identifiantController.text.trim().isEmpty) return;

    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
      _auditResult = null;
    });

    try {
      final authProvider = Provider.of<AuthProvider>(context, listen: false);
      final apiService = ApiService(prefs: authProvider.prefs);
      final result =
          await apiService.auditColis(_identifiantController.text.trim());
      if (mounted) {
        setState(() {
          _auditResult = result;
        });
      }
    } catch (e) {
      if (mounted) {
        String errorMessage = 'Erreur lors de l\'audit';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade50,
      appBar: AppBar(
        title: const Text('Audit Blockchain'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),
      body: SingleChildScrollView(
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
                        controller: _identifiantController,
                        decoration: const InputDecoration(
                          labelText: "Identifiant du colis",
                          border: OutlineInputBorder(),
                          prefixIcon: Icon(Icons.search),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _handleAudit,
                      icon: const Icon(Icons.verified),
                      label: const Text('Auditer'),
                    ),
                  ],
                ),
              ),
            ),
            if (_error != null)
              Card(
                color: Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(Icons.error, color: Colors.red.shade700),
                      const SizedBox(width: 8),
                      Expanded(
                          child: Text(_error!,
                              style: TextStyle(color: Colors.red.shade700))),
                    ],
                  ),
                ),
              ),
            if (_auditResult != null)
              Card(
                color: _auditResult!.isValid
                    ? Colors.green.shade50
                    : Colors.red.shade50,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            _auditResult!.isValid
                                ? Icons.check_circle
                                : Icons.error,
                            color: _auditResult!.isValid
                                ? Colors.green
                                : Colors.red,
                            size: 32,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              _auditResult!.isValid
                                  ? 'Intégrité vérifiée ✓'
                                  : 'Intégrité compromise ✗',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: _auditResult!.isValid
                                    ? Colors.green.shade700
                                    : Colors.red.shade700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(_auditResult!.message),
                      const SizedBox(height: 16),
                      Text(
                          'Nombre d\'événements: ${_auditResult!.nombreEvenements}'),
                      if (_auditResult!.details != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _auditResult!.details!,
                          style: const TextStyle(
                              fontFamily: 'monospace', fontSize: 12),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
