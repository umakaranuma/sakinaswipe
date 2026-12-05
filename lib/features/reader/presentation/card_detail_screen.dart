import 'package:flutter/material.dart';
import 'package:sakina_swipe/features/content/domain/content_card.dart';
import 'package:sakina_swipe/features/reader/presentation/card_deck.dart';

/// A single card opened from a list.
class CardDetailScreen extends StatelessWidget {
  const CardDetailScreen({required this.card, super.key});

  static Route<void> route(ContentCard card) =>
      MaterialPageRoute(builder: (_) => CardDetailScreen(card: card));

  final ContentCard card;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(card.type.label)),
      body: SafeArea(child: CardDeck(cards: [card])),
    );
  }
}
