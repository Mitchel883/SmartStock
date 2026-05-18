import 'package:flutter/material.dart';
import 'package:flutter_example_app/models/flashcard.dart';
import 'package:flutter_example_app/services/sensor_service.dart';
import "package:flutter/services.dart";
import "dart:async";

class FlashcardScreen extends StatefulWidget {
  final String title;
  final List<Flashcard> flashcards;

  const FlashcardScreen({
    super.key,
    required this.title,
    required this.flashcards,
  });

  @override
  State<StatefulWidget> createState() => _FlashcardScreenState();
}

class _FlashcardScreenState extends State<FlashcardScreen> {
  late List<Flashcard> _cards;
  final PageController _pageController = PageController();
  final Set<int> _flipped = {};
  final SensorService _sensorService = SensorService();
  StreamSubscription? _accelSub;
  StreamSubscription? _gyroSub;
  bool _sensorsEnabled = true;
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    _cards = widget.flashcards.toList()..shuffle();
    _pageController.addListener(() {
      final page = _pageController.page;
      if (page != null && mounted) {
        setState(() => _currentPage = page.round());
      }
    });
    _initSensors();
  }

  void _initSensors() {
    double lastMagnitude = 0;
    _accelSub = _sensorService.accelerometer.listen((event) {
      if (!_sensorsEnabled) return;
      final mag = SensorService.computeMagnitude(event);
      if (SensorService.isShaking(mag, threshold: 35.0) &&
          mag > lastMagnitude) {
        _shuffleCards();
      }
      lastMagnitude = mag;
    });

    double lastGyroX = 0;
    _gyroSub = _sensorService.gyroscope.listen((event) {
      if (!_sensorsEnabled) return;
      if ((event.x - lastGyroX).abs() > 4.0) {
        _toggleFlip();
      }
      lastGyroX = event.x;
    });
  }

  void _shuffleCards() {
    HapticFeedback.mediumImpact();
    setState(() {
      _cards.shuffle();
      _flipped.clear();
      _pageController.jumpToPage(0);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('¡Tarjetas mezcladas!'),
        duration: Duration(milliseconds: 600),
      ),
    );
  }

  void _toggleFlip() {
    HapticFeedback.lightImpact();
    final currentPage = _pageController.hasClients
        ? _pageController.page?.round() ?? 0
        : 0;
    setState(() {
      if (_flipped.contains(currentPage)) {
        _flipped.remove(currentPage);
      } else {
        _flipped.add(currentPage);
      }
    });
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.title} (${_cards.length})'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(_sensorsEnabled ? Icons.sensors : Icons.sensors_off),
            tooltip: _sensorsEnabled
                ? 'Desactivar sensores'
                : 'Activar sensores',
            onPressed: () => setState(() => _sensorsEnabled = !_sensorsEnabled),
          ),
          IconButton(
            icon: const Icon(Icons.shuffle),
            tooltip: 'Mezclar',
            onPressed: _shuffleCards,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: _cards.length,
              itemBuilder: (context, index) {
                final card = _cards[index];
                final isFlipped = _flipped.contains(index);

                return GestureDetector(
                  onTap: _toggleFlip,
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 300),
                      child: isFlipped
                          ? _buildAnswerSide(card, theme)
                          : _buildQuestionSide(card, theme),
                    ),
                  ),
                );
              },
            ),
          ),
          _buildProgressBar(theme),
        ],
      ),
    );
  }

  Widget _buildQuestionSide(Flashcard card, ThemeData theme) {
    return Card(
      key: const ValueKey('question'),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.primaryContainer,
              theme.colorScheme.primary.withValues(alpha: 0.3),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.help_outline,
              size: 48,
              color: theme.colorScheme.primary,
            ),
            const SizedBox(height: 24),
            Text(
              card.question,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Toca la tarjeta o inclina el dispositivo para ver la respuesta',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAnswerSide(Flashcard card, ThemeData theme) {
    return Card(
      key: const ValueKey('answer'),
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              theme.colorScheme.tertiaryContainer,
              theme.colorScheme.tertiary.withValues(alpha: 0.3),
            ],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.lightbulb, size: 48, color: theme.colorScheme.tertiary),
            const SizedBox(height: 24),
            Text(
              card.answer,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Toca para volver a la pregunta',
              style: theme.textTheme.bodySmall?.copyWith(
                color: Colors.grey[600],
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar(ThemeData theme) {
    final current = _currentPage + 1;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
      child: Column(
        children: [
          LinearProgressIndicator(
            value: current / _cards.length,
            minHeight: 8,
            borderRadius: BorderRadius.circular(4),
          ),
          const SizedBox(height: 8),
          Text(
            '$current de ${_cards.length}',
            style: theme.textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }
}
