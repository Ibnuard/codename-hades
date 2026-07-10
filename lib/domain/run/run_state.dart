import '../boons/run_boon.dart';
import '../cards/card.dart';

enum RunStatus { active, victory, defeated }

class RunState {
  RunState({
    required this.nodeIndex,
    required List<RunBoon> boons,
    required this.status,
  }) : boons = List<RunBoon>.unmodifiable(boons);

  final int nodeIndex;
  final List<RunBoon> boons;
  final RunStatus status;

  static const int totalNodes = 4;

  bool get isBossNode => nodeIndex == totalNodes - 1;

  List<GameCard> applyBoons(List<GameCard> deck) {
    return deck.map((baseCard) {
      var card = baseCard;
      for (final boon in boons) {
        card = boon.apply(card);
      }
      return card;
    }).toList(growable: false);
  }

  RunState copyWith({
    int? nodeIndex,
    List<RunBoon>? boons,
    RunStatus? status,
  }) {
    return RunState(
      nodeIndex: nodeIndex ?? this.nodeIndex,
      boons: boons ?? this.boons,
      status: status ?? this.status,
    );
  }
}
