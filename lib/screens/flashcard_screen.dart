import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:campusconnect/theme.dart';
import 'package:campusconnect/services/ai_service.dart';
import 'package:campusconnect/services/database_service.dart';

class FlashcardScreen extends StatefulWidget {
  final String? initialTopic;
  const FlashcardScreen({super.key, this.initialTopic});

  @override
  State<FlashcardScreen> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  final AIService _aiService = AIService();
  DatabaseService? _db;

  List<Map<String, String>> _flashcards = [];
  bool _isLoading = false;
  bool _isSaving = false;
  int _currentIndex = 0;
  bool _isFlipped = false;
  String _currentTopic = '';

  final TextEditingController _topicController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      _db = DatabaseService(uid: user.uid);
    }
    if (widget.initialTopic != null) {
      _topicController.text = widget.initialTopic!;
      _generateCards();
    }
  }

  @override
  void dispose() {
    _topicController.dispose();
    super.dispose();
  }

  Future<void> _generateCards() async {
    if (_topicController.text.trim().isEmpty) return;

    setState(() {
      _isLoading = true;
      _flashcards = [];
      _currentIndex = 0;
      _isFlipped = false;
      _currentTopic = _topicController.text.trim();
    });

    final cards = await _aiService.generateFlashcards(_currentTopic);

    if (mounted) {
      setState(() {
        _flashcards = cards;
        _isLoading = false;
      });
      if (cards.isNotEmpty) {
        _saveCurrentDeck();
      }
    }
  }

  Future<void> _saveCurrentDeck() async {
    final db = _db;
    if (db == null || _flashcards.isEmpty || _currentTopic.isEmpty) return;
    setState(() => _isSaving = true);
    try {
      await db.saveFlashcardSet(_currentTopic, _flashcards);
    } catch (e) {
      debugPrint('FlashcardScreen: Failed to save deck: $e');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _loadSavedSet(String topic, List<Map<String, String>> cards) {
    setState(() {
      _currentTopic = topic;
      _topicController.text = topic;
      _flashcards = cards;
      _currentIndex = 0;
      _isFlipped = false;
    });
  }

  void _flipCard() => setState(() => _isFlipped = !_isFlipped);

  void _nextCard() {
    if (_currentIndex < _flashcards.length - 1) {
      setState(() {
        _currentIndex++;
        _isFlipped = false;
      });
    }
  }

  void _prevCard() {
    if (_currentIndex > 0) {
      setState(() {
        _currentIndex--;
        _isFlipped = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('AI Flashcard Generator'),
        elevation: 0,
        actions: [
          if (_isSaving)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              ),
            )
          else if (_flashcards.isNotEmpty)
            const Padding(
              padding: EdgeInsets.only(right: 16),
              child: Center(
                child: Icon(Icons.cloud_done_outlined, size: 20, color: Colors.green),
              ),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (_flashcards.isEmpty && !_isLoading) ...[
              Text(
                'Enter a topic to generate flashcards',
                style: theme.textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _topicController,
                decoration: const InputDecoration(
                  hintText: 'e.g., Photosynthesis, Data Structures, Civil War...',
                ),
                onSubmitted: (_) => _generateCards(),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _generateCards,
                child: const Text('Generate Cards'),
              ),
              const SizedBox(height: 32),
              _buildSavedDecks(isDark),
            ] else if (_isLoading) ...[
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('AI is crafting your study materials...'),
                    ],
                  ),
                ),
              ),
            ] else ...[
              LinearProgressIndicator(
                value: (_currentIndex + 1) / _flashcards.length,
                backgroundColor: isDark ? AppTheme.slate800 : AppTheme.slate100,
                valueColor: const AlwaysStoppedAnimation<Color>(AppTheme.primary),
              ),
              const SizedBox(height: 8),
              Text(
                'Card ${_currentIndex + 1} of ${_flashcards.length}',
                textAlign: TextAlign.center,
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 32),
              Expanded(
                child: GestureDetector(
                  onTap: _flipCard,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 300),
                    decoration: BoxDecoration(
                      color: _isFlipped
                          ? (isDark ? AppTheme.slate800 : Colors.white)
                          : (isDark ? AppTheme.primaryDark : AppTheme.primary),
                      borderRadius: BorderRadius.circular(30),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.primary.withValues(alpha: 0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                      border: Border.all(
                        color: _isFlipped ? AppTheme.primary : Colors.transparent,
                        width: 2,
                      ),
                    ),
                    padding: const EdgeInsets.all(32),
                    child: Center(
                      child: SingleChildScrollView(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _isFlipped ? 'ANSWER' : 'QUESTION',
                              style: TextStyle(
                                color: _isFlipped ? AppTheme.primary : Colors.white70,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              _isFlipped
                                  ? _flashcards[_currentIndex]['answer']!
                                  : _flashcards[_currentIndex]['question']!,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: _isFlipped
                                    ? (isDark ? Colors.white : AppTheme.slate900)
                                    : Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _prevCard,
                    icon: const Icon(Icons.arrow_back_ios_rounded),
                    color: _currentIndex > 0 ? AppTheme.primary : AppTheme.slate400,
                  ),
                  ElevatedButton.icon(
                    onPressed: () {
                      setState(() {
                        _flashcards = [];
                        _currentTopic = '';
                        _topicController.clear();
                      });
                    },
                    icon: const Icon(Icons.refresh),
                    label: const Text('New Topic'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.slate800,
                    ),
                  ),
                  IconButton(
                    onPressed: _nextCard,
                    icon: const Icon(Icons.arrow_forward_ios_rounded),
                    color: _currentIndex < _flashcards.length - 1
                        ? AppTheme.primary
                        : AppTheme.slate400,
                  ),
                ],
              ),
              const SizedBox(height: 24),
              const Text(
                'Tap the card to flip!',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppTheme.slate500, fontStyle: FontStyle.italic),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildSavedDecks(bool isDark) {
    final db = _db;
    if (db == null) return const SizedBox.shrink();

    return Expanded(
      child: StreamBuilder<QuerySnapshot>(
        stream: db.getFlashcardSets(),
        builder: (context, snapshot) {
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const SizedBox.shrink();
          }

          final sets = snapshot.data!.docs;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'SAVED DECKS',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.5,
                      color: AppTheme.slate500,
                    ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: sets.length,
                  itemBuilder: (context, index) {
                    final doc = sets[index];
                    final data = doc.data() as Map<String, dynamic>;
                    final topic = data['topic']?.toString() ?? 'Untitled';
                    final rawCards = data['cards'] as List? ?? [];
                    final cards = rawCards.map((c) {
                      final map = c as Map<String, dynamic>;
                      return {
                        'question': (map['question'] ?? '').toString(),
                        'answer': (map['answer'] ?? '').toString(),
                      };
                    }).toList();

                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      child: ListTile(
                        leading: const Icon(Icons.style_outlined, color: AppTheme.primary),
                        title: Text(
                          topic,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Text('${cards.length} cards'),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete_outline, size: 18, color: AppTheme.slate400),
                          onPressed: () => db.deleteFlashcardSet(doc.id),
                          tooltip: 'Delete deck',
                        ),
                        onTap: () => _loadSavedSet(topic, cards),
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
