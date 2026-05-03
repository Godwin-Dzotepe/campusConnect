import 'package:flutter/material.dart';
import 'package:campusconnect/theme.dart';
import 'package:campusconnect/services/ai_service.dart';

class PartnerSuggestionDialog extends StatefulWidget {
  const PartnerSuggestionDialog({super.key});

  @override
  State<PartnerSuggestionDialog> createState() => _PartnerSuggestionDialogState();
}

class _PartnerSuggestionDialogState extends State<PartnerSuggestionDialog> {
  final AIService _aiService = AIService();
  bool _isLoading = true;
  Map<String, dynamic>? _suggestedPartner;
  String? _suggestionId;

  @override
  void initState() {
    super.initState();
    _loadSuggestion();
  }

  Future<void> _loadSuggestion() async {
    try {
      // Check for pending suggestions first
      final pending = await _aiService.getPendingSuggestions();
      if (pending.isNotEmpty) {
        setState(() {
          _suggestedPartner = pending.first;
          _suggestionId = pending.first['id'];
          _isLoading = false;
        });
        return;
      }

      // Generate new suggestion
      final suggestion = await _aiService.getWeeklyPartnerSuggestion();
      if (suggestion != null) {
        final newPending = await _aiService.getPendingSuggestions();
        setState(() {
          _suggestedPartner = suggestion;
          _suggestionId = newPending.isNotEmpty ? newPending.first['id'] : null;
          _isLoading = false;
        });
      } else {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint('Error loading suggestion: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _acceptSuggestion() async {
    if (_suggestionId == null) return;
    try {
      await _aiService.acceptPartnerSuggestion(_suggestionId!);
      await _aiService.saveLastSuggestionCheck();
      if (mounted) {
        Navigator.of(context).pop(true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Great! You\'ve been connected with ${_suggestedPartner?['partnerName'] ?? _suggestedPartner?['name']}!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    } catch (e) {
      debugPrint('Error accepting suggestion: $e');
      if (mounted) Navigator.of(context).pop(false);
    }
  }

  Future<void> _declineSuggestion() async {
    if (_suggestionId != null) {
      try {
        await _aiService.declinePartnerSuggestion(_suggestionId!);
        await _aiService.saveLastSuggestionCheck();
      } catch (e) {
        debugPrint('Error declining suggestion: $e');
      }
    }
    if (mounted) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: _isLoading
            ? _buildLoadingState()
            : _suggestedPartner != null
                ? _buildSuggestionContent()
                : _buildNoSuggestionContent(),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.primary.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.auto_awesome, color: AppTheme.primary, size: 32),
        ),
        const SizedBox(height: 16),
        const Text(
          'Finding Your Study Partner...',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 8),
        const Text(
          'AI is analyzing profiles to find your perfect match',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 24),
        const CircularProgressIndicator(color: AppTheme.primary),
      ],
    );
  }

  Widget _buildSuggestionContent() {
    final name = _suggestedPartner?['partnerName'] ?? _suggestedPartner?['name'] ?? 'Unknown';
    final department = _suggestedPartner?['department'] ?? 'Unknown department';
    final school = _suggestedPartner?['school'] ?? 'Unknown school';

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppTheme.primary, AppTheme.primary.withValues(alpha: 0.7)],
            ),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.people, color: Colors.white, size: 32),
        ),
        const SizedBox(height: 16),
        const Text(
          'Weekly Study Partner',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        const SizedBox(height: 8),
        const Text(
          'AI has found a great study partner for you!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 24),

        // Partner Card
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppTheme.backgroundLight,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppTheme.primary.withValues(alpha: 0.2)),
          ),
          child: Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: AppTheme.primary.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.primary, width: 2),
                ),
                child: const Icon(Icons.person, color: AppTheme.primary, size: 30),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      department,
                      style: const TextStyle(color: AppTheme.primary, fontSize: 12),
                    ),
                    Text(
                      school,
                      style: const TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.thumb_up, size: 12, color: Colors.green),
                    SizedBox(width: 4),
                    Text(
                      'Match',
                      style: TextStyle(
                        color: Colors.green,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),

        // Action Buttons
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _declineSuggestion,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  side: const BorderSide(color: Colors.grey),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Maybe Later', style: TextStyle(color: Colors.grey)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: _acceptSuggestion,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text('Connect!', style: TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        const Text(
          'New suggestions every week',
          style: TextStyle(color: Colors.grey, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildNoSuggestionContent() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.orange.withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.search_off, color: Colors.orange, size: 32),
        ),
        const SizedBox(height: 16),
        const Text(
          'No Matches Yet',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        const SizedBox(height: 8),
        const Text(
          'We couldn\'t find a study partner match right now. '
          'Try updating your profile with your interests!',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.grey),
        ),
        const SizedBox(height: 24),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pushNamed(context, '/profile');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              padding: const EdgeInsets.symmetric(vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Update Profile', style: TextStyle(color: Colors.white)),
          ),
        ),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Skip for now'),
        ),
      ],
    );
  }
}

// Helper function to show the dialog
Future<bool?> showPartnerSuggestionDialog(BuildContext context) {
  return showDialog<bool>(
    context: context,
    barrierDismissible: false,
    builder: (context) => const PartnerSuggestionDialog(),
  );
}
