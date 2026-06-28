import 'package:dartchess/dartchess.dart';

class Evalution {
  String position;
  Side turn;

  Evalution(this.position, this.turn);

  /// Evaluates the current chess position and returns a numeric score.
  ///
  /// The score is calculated from White's perspective:
  /// - Positive values favor White.
  /// - Negative values favor Black.
  /// - `double.infinity` indicates a winning position for White.
  /// - `double.negativeInfinity` indicates a winning position for Black.
  /// - `0.0` indicates a draw or equal material balance.
  ///
  /// The evaluation is based on material count using standard piece values.
  double evaluate() {
    final setup = Setup.parseFen(position);
    final chess = Chess.fromSetup(setup);
    
    // Check the position's outcome (if already determined).
    Outcome? outcome = chess.outcome;
    if (outcome != null) {
      if (outcome.winner == Side.white) {
        return double.infinity; // White wins
      } else if (outcome.winner == Side.black) {
        return double.negativeInfinity; // Black wins
      } else {
        return 0.0; // Draw
      }
    }

    // Calculate material score.
    double whiteScore = 0.0;
    double blackScore = 0.0;

    chess.board.materialCount(Side.white)
    .entries.forEach((entry) {
      final pieceType = entry.key;
      final count = entry.value;
      whiteScore += _getPieceValue(pieceType) * count;
    });
    chess.board.materialCount(Side.black)
    .entries.forEach((entry) {
      final pieceType = entry.key;
      final count = entry.value;
      blackScore += _getPieceValue(pieceType) * count;
    });

    return whiteScore - blackScore;
  }

  /// Returns the standard value of a chess piece type.
  double _getPieceValue(Role pieceType) {
    switch (pieceType) {
      case Role.pawn:
        return 1.0;
      case Role.knight:
        return 3.0;
      case Role.bishop:
        return 3.0;
      case Role.rook:
        return 5.0;
      case Role.queen:
        return 9.0;
      case Role.king:
        return 0.0; // King is invaluable
    }
  }
}