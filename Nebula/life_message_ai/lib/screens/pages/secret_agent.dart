import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:life_message_ai/screens/pages/home_screen.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:life_message_ai/api/api_list.dart';
import 'package:life_message_ai/l10n/l10n.dart';
import 'package:life_message_ai/main.dart';

class SecretNote {
  final int id;
  final String text;
  final String timestamp;

  SecretNote({
    required this.id,
    required this.text,
    required this.timestamp,
  });

  factory SecretNote.fromJson(Map<String, dynamic> json) {
    return SecretNote(
      id: json['id'] ?? 0,
      text: json['text'] ?? '',
      timestamp: json['timestamp'] ?? '',
    );
  }
}

class SecretAgent extends StatefulWidget {
  const SecretAgent({super.key});

  @override
  State<SecretAgent> createState() => _SecretAgentState();
}

class _SecretAgentState extends State<SecretAgent> {
  final TextEditingController _msgController = TextEditingController();
  List<SecretNote> _logs = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchLogs();
  }

  /* ---------------- LANGUAGE ---------------- */

  Future<void> _toggleLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final current = prefs.getString('lang') ?? 'en';
    final next = current == 'en' ? 'ka' : 'en';
    await prefs.setString('lang', next);
    MyApp.setLocale(context, Locale(next));
  }

  Widget _buildLanguageSwitcher(bool isMobile) {
    final currentLocale = Localizations.localeOf(context);

    return Positioned(
      top: 16,
      right: 16,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Material(
          color: Colors.black,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _langBtn('🇬🇪 GEO', 'ka', currentLocale, isMobile),
              Container(width: 1, color: const Color(0xFF166534)),
              _langBtn('🇺🇸 ENG', 'en', currentLocale, isMobile),
            ],
          ),
        ),
      ),
    );
  }

  Widget _langBtn(
    String text,
    String code,
    Locale current,
    bool isMobile,
  ) {
    final selected = current.languageCode == code;
    return GestureDetector(
      onTap: _toggleLanguage,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 14,
          vertical: isMobile ? 10 : 12,
        ),
        color: selected ? const Color(0xFF15803D) : Colors.transparent,
        child: Text(
          text,
          style: TextStyle(
            fontSize: isMobile ? 12 : 13,
            fontWeight: FontWeight.bold,
            color: selected ? Colors.white : const Color(0xFF4ADE80),
          ),
        ),
      ),
    );
  }

  /* ---------------- API ---------------- */

  Future<void> _fetchLogs() async {
    setState(() => _isLoading = true);
    try {
      final res = await http.get(Uri.parse(ApiList.secretMessage));
      if (res.statusCode == 200) {
        final List data = json.decode(res.body);
        _logs = data.map((e) => SecretNote.fromJson(e)).toList();
      }
    } catch (_) {
      _showAlert(context.l10n.fetchLogsError);
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _sendToBackend() async {
    final msg = _msgController.text.trim();
    if (msg.isEmpty) {
      _showAlert(context.l10n.emptySecretWarning);
      return;
    }

    try {
      final res = await http.post(
        Uri.parse(ApiList.secretMessage),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'my_secret': msg}),
      );
      if (res.statusCode == 200 || res.statusCode == 201) {
        _msgController.clear();
        _fetchLogs();
      }
    } catch (_) {
      _showAlert(context.l10n.transmissionFailed);
    }
  }

  Future<void> _deleteLog(int id) async {
    final ok = await _confirm(context.l10n.deleteConfirmation);
    if (!ok) return;

    try {
      await http.delete(Uri.parse(ApiList.secretMessageById(id)));
      setState(() => _logs.removeWhere((e) => e.id == id));
    } catch (_) {
      _showAlert(context.l10n.deleteFailed);
    }
  }

  /* ---------------- HELPERS ---------------- */

  void _showAlert(String msg) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(context.l10n.alert),
        content: Text(msg),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.l10n.ok),
          )
        ],
      ),
    );
  }

  Future<bool> _confirm(String msg) async {
    return await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            title: Text(context.l10n.confirmation),
            content: Text(msg),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(context.l10n.cancel),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(context.l10n.delete),
              ),
            ],
          ),
        ) ??
        false;
  }

  String _time(String ts) {
    try {
      final d = DateTime.parse(ts).toLocal();
      return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    } catch (_) {
      return '--:--';
    }
  }

  /* ---------------- BUILD ---------------- */

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF111827),

      /* -------- FAB -------- */
      floatingActionButton: LayoutBuilder(
        builder: (context, c) {
          final isMobile = c.maxWidth < 480;

          return isMobile
              ? FloatingActionButton(
                  backgroundColor: const Color(0xFF15803D),
                  elevation: 10,
                  onPressed: _goHome,
                  child: const Icon(
                    Icons.home_rounded,
                    color: Color(0xFFD1FAE5),
                  ),
                )
              : FloatingActionButton.extended(
                  backgroundColor: const Color(0xFF15803D),
                  elevation: 12,
                  onPressed: _goHome,
                  icon: const Icon(
                    Icons.home_rounded,
                    color: Color(0xFFD1FAE5),
                  ),
                  label: Text(
                    '',
                    style: const TextStyle(
                      color: Color(0xFFD1FAE5),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                      fontFamily: 'monospace',
                    ),
                  ),
                );
        },
      ),

      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,

      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, c) {
            final isMobile = c.maxWidth < 480;

            return Stack(
              children: [
                Center(
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 600),
                    padding: EdgeInsets.all(isMobile ? 8 : 16),
                    child: Card(
                      color: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                        side: const BorderSide(
                          color: Color(0xFF15803D),
                          width: 2,
                        ),
                      ),
                      child: Padding(
                        padding: EdgeInsets.all(isMobile ? 12 : 24),
                        child: Column(
                          children: [
                            _header(isMobile),
                            const Divider(color: Color(0xFF166534)),
                            _inputArea(isMobile),
                            const SizedBox(height: 16),
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                context.l10n.recentTransmissions,
                                style: const TextStyle(
                                  color: Color(0xFF16A34A),
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            Expanded(child: _logsArea()),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                _buildLanguageSwitcher(isMobile),
              ],
            );
          },
        ),
      ),
    );
  }

  void _goHome() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  /* ---------------- UI PARTS ---------------- */

  Widget _header(bool isMobile) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          context.l10n.secretAgentTitle,
          style: TextStyle(
            color: const Color(0xFF4ADE80),
            fontSize: isMobile ? 18 : 20,
            fontWeight: FontWeight.bold,
            fontFamily: 'monospace',
            letterSpacing: 1.2,
          ),
        ),
        const Text(
          'LIVE',
          style: TextStyle(color: Colors.red, fontFamily: 'monospace'),
        ),
      ],
    );
  }

  Widget _inputArea(bool isMobile) {
    return isMobile
        ? Column(
            children: [
              _input(),
              const SizedBox(height: 12),
              _sendBtn(true),
            ],
          )
        : Row(
            children: [
              Expanded(child: _input()),
              const SizedBox(width: 12),
              _sendBtn(false),
            ],
          );
  }

  Widget _input() {
    return TextField(
      controller: _msgController,
      maxLines: 2,
      cursorColor: const Color(0xFF4ADE80),
      style: const TextStyle(
        color: Colors.white,
        fontFamily: 'monospace',
      ),
      decoration: InputDecoration(
        hintText: context.l10n.secretInputHint,
        filled: true,
        fillColor: const Color(0xFF020617),
        prefixIcon:
            const Icon(Icons.lock_outline, color: Color(0xFF4ADE80)),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: Color(0xFF166534)),
        ),
      ),
      onSubmitted: (_) => _sendToBackend(),
    );
  }

  Widget _sendBtn(bool full) {
    return SizedBox(
      width: full ? double.infinity : null,
      height: 52,
      child: ElevatedButton.icon(
        onPressed: _sendToBackend,
        icon: const Icon(Icons.send, color: Colors.white),
        label: Text(context.l10n.transmit,style: TextStyle(color: Colors.white),),
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF15803D),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
    );
  }

  Widget _logsArea() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF4ADE80)),
      );
    }

    if (_logs.isEmpty) {
      return Center(
        child: Text(
          context.l10n.noIntelligenceYet,
          style: const TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: _logs.length,
      itemBuilder: (_, i) {
        final l = _logs[i];
        return ListTile(
          title: Text(
            l.text,
            style: const TextStyle(color: Color(0xFF4ADE80)),
          ),
          subtitle: Text(_time(l.timestamp)),
          trailing: IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _deleteLog(l.id),
          ),
        );
      },
    );
  }
}
