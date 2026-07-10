import 'dart:collection';

import '../../core/constants.dart';
import '../cards/card.dart';
import '../cards/card_values.dart';

/// Which player owns a card / cell.
enum PlayerSide { player, enemy }

/// A single cell on the 3x3 board.
class BoardCell {
  const BoardCell({this.card, this.owner});

  final GameCard? card;
  final PlayerSide? owner;

  bool get isEmpty => card == null;

  BoardCell copyWith({GameCard? card, PlayerSide? owner}) {
    return BoardCell(card: card ?? this.card, owner: owner ?? this.owner);
  }

  @override
  String toString() => isEmpty ? '[_]' : '[${owner!.name[0]}${card!.name[0]}]';
}

/// 3x3 board state. Immutable — every mutation returns a new Board.
class Board {
  Board._(List<BoardCell> cells)
    : _cells = List<BoardCell>.unmodifiable(cells);
  Board.empty()
    : _cells = List<BoardCell>.unmodifiable(
        List.filled(GameConstants.totalCells, const BoardCell()),
      );

  final List<BoardCell> _cells;

  UnmodifiableListView<BoardCell> get cells => UnmodifiableListView(_cells);

  BoardCell cellAt(int index) => _cells[index];
  GameCard? cardAt(int index) => _cells[index].card;
  PlayerSide? ownerAt(int index) => _cells[index].owner;

  /// Row-major index from (row, col).
  static int indexOf(int row, int col) => row * GameConstants.gridCols + col;
  static (int, int) coordsOf(int index) =>
      (index ~/ GameConstants.gridCols, index % GameConstants.gridCols);

  bool isFull() => _cells.every((c) => !c.isEmpty);

  int countFor(PlayerSide side) =>
      _cells.where((c) => c.owner == side).length;

  /// Returns neighbor index in a direction, or null if out of bounds.
  static int? neighborOf(int index, Direction dir) {
    final (row, col) = coordsOf(index);
    switch (dir) {
      case Direction.top:
        if (row == 0) return null;
        return indexOf(row - 1, col);
      case Direction.right:
        if (col == GameConstants.gridCols - 1) return null;
        return indexOf(row, col + 1);
      case Direction.bottom:
        if (row == GameConstants.gridRows - 1) return null;
        return indexOf(row + 1, col);
      case Direction.left:
        if (col == 0) return null;
        return indexOf(row, col - 1);
    }
  }

  /// Returns a new board with a cell replaced.
  Board withCell(int index, BoardCell cell) {
    return Board._([..._cells]..[index] = cell);
  }

  @override
  String toString() {
    final b = StringBuffer();
    for (var r = 0; r < GameConstants.gridRows; r++) {
      for (var c = 0; c < GameConstants.gridCols; c++) {
        b.write(_cells[indexOf(r, c)]);
      }
      b.writeln();
    }
    return b.toString();
  }
}
