import 'package:dartchess/dartchess.dart';

class Evalution {
  String position;
  Side turn;

  static final List<double> whiteKingSquareMultipliers = [
    2.8, 2.2, 1.8, 1.2, 1.2, 1.8, 2.2, 2.8,
    1.8, 1.6, 1.4, 1.1, 1.1, 1.4, 1.6, 1.8,
    1.2, 1.1, 1.0, 0.9, 0.9, 1.0, 1.1, 1.2,
    0.9, 0.9, 0.8, 0.7, 0.7, 0.8, 0.9, 0.9,
    0.7, 0.7, 0.6, 0.6, 0.6, 0.6, 0.7, 0.7,
    0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6,
    0.5, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.5,
    0.5, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.5,
  ];

  static final List<double> blackKingSquareMultipliers = [
    0.5, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.5,
    0.5, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.5,
    0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6, 0.6,
    0.7, 0.7, 0.6, 0.6, 0.6, 0.6, 0.7, 0.7,
    0.9, 0.9, 0.8, 0.7, 0.7, 0.8, 0.9, 0.9,
    1.2, 1.1, 1.0, 0.9, 0.9, 1.0, 1.1, 1.2,
    1.8, 1.6, 1.4, 1.1, 1.1, 1.4, 1.6, 1.8,
    2.8, 2.2, 1.8, 1.2, 1.2, 1.8, 2.2, 2.8,
  ];

  static final List<double> whiteQueenSquareMultipliers = [
    0.7, 1.0, 1.4, 1.8, 1.8, 1.4, 1.0, 0.7,
    1.0, 1.3, 1.8, 2.4, 2.4, 1.8, 1.3, 1.0,
    1.4, 1.8, 2.4, 2.8, 2.8, 2.4, 1.8, 1.4,
    1.8, 2.2, 2.8, 3.0, 3.0, 2.8, 2.2, 1.8,
    1.8, 2.2, 2.8, 3.0, 3.0, 2.8, 2.2, 1.8,
    1.4, 1.8, 2.4, 2.8, 2.8, 2.4, 1.8, 1.4,
    1.0, 1.3, 1.8, 2.4, 2.4, 1.8, 1.3, 1.0,
    0.7, 1.0, 1.4, 1.8, 1.8, 1.4, 1.0, 0.7,
  ];

  static final List<double> blackQueenSquareMultipliers = [
    0.7, 1.0, 1.4, 1.8, 1.8, 1.4, 1.0, 0.7,
    1.0, 1.3, 1.8, 2.4, 2.4, 1.8, 1.3, 1.0,
    1.4, 1.8, 2.4, 2.8, 2.8, 2.4, 1.8, 1.4,
    1.8, 2.2, 2.8, 3.0, 3.0, 2.8, 2.2, 1.8,
    1.8, 2.2, 2.8, 3.0, 3.0, 2.8, 2.2, 1.8,
    1.4, 1.8, 2.4, 2.8, 2.8, 2.4, 1.8, 1.4,
    1.0, 1.3, 1.8, 2.4, 2.4, 1.8, 1.3, 1.0,
    0.7, 1.0, 1.4, 1.8, 1.8, 1.4, 1.0, 0.7,
  ];

  static final List<double> whitePawnSquareMultipliers = [
    1.0, 1.1, 1.2, 1.3, 1.3, 1.2, 1.1, 1.0,
    1.1, 1.2, 1.4, 1.6, 1.6, 1.4, 1.2, 1.1,
    1.2, 1.4, 1.6, 1.8, 1.8, 1.6, 1.4, 1.2,
    1.4, 1.6, 1.8, 2.0, 2.0, 1.8, 1.6, 1.4,
    1.6, 1.8, 2.0, 2.2, 2.2, 2.0, 1.8, 1.6,
    1.8, 2.0, 2.2, 2.6, 2.6, 2.2, 2.0, 1.8,
    2.2, 2.4, 2.6, 2.8, 2.8, 2.6, 2.4, 2.2,
    3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0,
  ];

  static final List<double> blackPawnSquareMultipliers = [
    3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0, 3.0,
    2.2, 2.4, 2.6, 2.8, 2.8, 2.6, 2.4, 2.2,
    1.8, 2.0, 2.2, 2.6, 2.6, 2.2, 2.0, 1.8,
    1.6, 1.8, 2.0, 2.2, 2.2, 2.0, 1.8, 1.6,
    1.4, 1.6, 1.8, 2.0, 2.0, 1.8, 1.6, 1.4,
    1.2, 1.4, 1.6, 1.8, 1.8, 1.6, 1.4, 1.2,
    1.1, 1.2, 1.4, 1.6, 1.6, 1.4, 1.2, 1.1,
    1.0, 1.1, 1.2, 1.3, 1.3, 1.2, 1.1, 1.0,
  ];

  static final List<double> whiteKnightSquareMultipliers = [
    0.5, 0.7, 0.8, 0.9, 0.9, 0.8, 0.7, 0.5,
    0.7, 1.0, 1.2, 1.4, 1.4, 1.2, 1.0, 0.7,
    0.8, 1.2, 1.6, 1.8, 1.8, 1.6, 1.2, 0.8,
    0.9, 1.4, 1.8, 2.0, 2.0, 1.8, 1.4, 0.9,
    0.9, 1.4, 1.8, 2.0, 2.0, 1.8, 1.4, 0.9,
    0.8, 1.2, 1.6, 1.8, 1.8, 1.6, 1.2, 0.8,
    0.7, 1.0, 1.2, 1.4, 1.4, 1.2, 1.0, 0.7,
    0.5, 0.7, 0.8, 0.9, 0.9, 0.8, 0.7, 0.5,
  ];

  static final List<double> blackKnightSquareMultipliers = [
    0.5, 0.7, 0.8, 0.9, 0.9, 0.8, 0.7, 0.5,
    0.7, 1.0, 1.2, 1.4, 1.4, 1.2, 1.0, 0.7,
    0.8, 1.2, 1.6, 1.8, 1.8, 1.6, 1.2, 0.8,
    0.9, 1.4, 1.8, 2.0, 2.0, 1.8, 1.4, 0.9,
    0.9, 1.4, 1.8, 2.0, 2.0, 1.8, 1.4, 0.9,
    0.8, 1.2, 1.6, 1.8, 1.8, 1.6, 1.2, 0.8,
    0.7, 1.0, 1.2, 1.4, 1.4, 1.2, 1.0, 0.7,
    0.5, 0.7, 0.8, 0.9, 0.9, 0.8, 0.7, 0.5,
  ];

  static final List<double> whiteRookSquareMultipliers = [
    0.6, 0.8, 1.0, 1.2, 1.2, 1.0, 0.8, 0.6,
    0.8, 1.0, 1.2, 1.4, 1.4, 1.2, 1.0, 0.8,
    0.9, 1.1, 1.3, 1.5, 1.5, 1.3, 1.1, 0.9,
    1.0, 1.2, 1.4, 1.6, 1.6, 1.4, 1.2, 1.0,
    1.1, 1.3, 1.6, 1.8, 1.8, 1.6, 1.3, 1.1,
    1.3, 1.5, 1.8, 2.2, 2.2, 1.8, 1.5, 1.3,
    1.6, 1.8, 2.2, 2.7, 2.7, 2.2, 1.8, 1.6,
    1.8, 2.0, 2.4, 2.8, 2.8, 2.4, 2.0, 1.8,
  ];

  static final List<double> blackRookSquareMultipliers = [
    1.8, 2.0, 2.4, 2.8, 2.8, 2.4, 2.0, 1.8,
    1.6, 1.8, 2.2, 2.7, 2.7, 2.2, 1.8, 1.6,
    1.3, 1.5, 1.8, 2.2, 2.2, 1.8, 1.5, 1.3,
    1.1, 1.3, 1.6, 1.8, 1.8, 1.6, 1.3, 1.1,
    1.0, 1.2, 1.4, 1.6, 1.6, 1.4, 1.2, 1.0,
    0.9, 1.1, 1.3, 1.5, 1.5, 1.3, 1.1, 0.9,
    0.8, 1.0, 1.2, 1.4, 1.4, 1.2, 1.0, 0.8,
    0.6, 0.8, 1.0, 1.2, 1.2, 1.0, 0.8, 0.6,
  ];

  static final List<double> whiteBishopSquareMultipliers = [
    0.6, 0.8, 1.0, 1.3, 1.3, 1.0, 0.8, 0.6,
    0.8, 1.0, 1.3, 1.7, 1.7, 1.3, 1.0, 0.8,
    1.0, 1.3, 1.7, 2.1, 2.1, 1.7, 1.3, 1.0,
    1.2, 1.5, 1.9, 2.4, 2.4, 1.9, 1.5, 1.2,
    1.2, 1.5, 1.9, 2.4, 2.4, 1.9, 1.5, 1.2,
    1.0, 1.3, 1.7, 2.1, 2.1, 1.7, 1.3, 1.0,
    0.8, 1.0, 1.3, 1.7, 1.7, 1.3, 1.0, 0.8,
    0.6, 0.8, 1.0, 1.3, 1.3, 1.0, 0.8, 0.6,
  ];

  static final List<double> blackBishopSquareMultipliers = [
    0.6, 0.8, 1.0, 1.3, 1.3, 1.0, 0.8, 0.6,
    0.8, 1.0, 1.3, 1.7, 1.7, 1.3, 1.0, 0.8,
    1.0, 1.3, 1.7, 2.1, 2.1, 1.7, 1.3, 1.0,
    1.2, 1.5, 1.9, 2.4, 2.4, 1.9, 1.5, 1.2,
    1.2, 1.5, 1.9, 2.4, 2.4, 1.9, 1.5, 1.2,
    1.0, 1.3, 1.7, 2.1, 2.1, 1.7, 1.3, 1.0,
    0.8, 1.0, 1.3, 1.7, 1.7, 1.3, 1.0, 0.8,
    0.6, 0.8, 1.0, 1.3, 1.3, 1.0, 0.8, 0.6,
  ];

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
    
    // Evaluate positional multipliers for each piece on the board
    var pieces = chess.board.pieces;
    for (var piece in pieces) {
      if (piece.$2.color == Side.white) {
        switch (piece.$2.role) {
          case Role.pawn:
            blackScore -= 1.0;
            blackScore += blackPawnSquareMultipliers[piece.$1.value] * 1.0;
            break;
          case Role.bishop:
            blackScore -= 3.0;
            blackScore += blackBishopSquareMultipliers[piece.$1.value] * 3.0;
            break;
          case Role.knight:
            blackScore -= 3.0;
            blackScore += blackKnightSquareMultipliers[piece.$1.value] * 3.0;
            break;
          case Role.rook:
            blackScore -= 5.0;
            blackScore += blackRookSquareMultipliers[piece.$1.value] * 5.0;
            break;
          case Role.queen:
            blackScore -= 9.0;
            blackScore += blackQueenSquareMultipliers[piece.$1.value] * 9.0;
            break;
          case Role.king:
            blackScore += blackKingSquareMultipliers[piece.$1.value] * 1.0; // King is invaluable, but we can still use positional multipliers
            break;
        }
      } else {
        switch (piece.$2.role) {
          case Role.pawn:
            whiteScore -= 1.0;
            whiteScore += whitePawnSquareMultipliers[piece.$1.value] * 1.0;
            break;
          case Role.bishop:
            whiteScore -= 3.0;
            whiteScore += whiteBishopSquareMultipliers[piece.$1.value] * 3.0;
            break;
          case Role.knight:
            whiteScore -= 3.0;
            whiteScore += whiteKnightSquareMultipliers[piece.$1.value] * 3.0;
            break;
          case Role.rook:
            whiteScore -= 5.0;
            whiteScore += whiteRookSquareMultipliers[piece.$1.value] * 5.0;
            break;
          case Role.queen:
            whiteScore -= 9.0;
            whiteScore += whiteQueenSquareMultipliers[piece.$1.value] * 9.0;
            break;
          case Role.king:
            whiteScore += whiteKingSquareMultipliers[piece.$1.value] * 1.0; // King is invaluable, but we can still use positional multipliers
            break;
        }
      }
    }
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