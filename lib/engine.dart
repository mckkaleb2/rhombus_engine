import 'package:dartchess/dartchess.dart';
import 'package:rhombus_engine/evalution.dart';

class _MoveScore {
  final Move move;
  final double score;

  const _MoveScore({required this.move, required this.score});
}

/// A simple UCI-compatible chess engine wrapper.
///
/// `Engine` maintains a current `Position` from `dartchess` and can process
/// basic UCI commands such as `uci`, `isready`, `ucinewgame`, `position`,
/// `go`, `stop`, `eval`, and `quit`.
class Engine {
  /// The engine name returned by the `uci` command.
  static const String name = 'Rhombus Engine';

  /// The engine author returned by the `uci` command.
  static const String author = 'Kaleb McKinney';

  Position _position = Chess.initial;

  /// Creates a new engine instance initialized to the standard starting position.
  Engine();

  /// The current chess position managed by the engine.
  ///
  /// This is the last position set by a `position` command or reset by
  /// `ucinewgame`.
  Position get position => _position;

  /// Processes a single UCI command string and returns the engine response lines.
  ///
  /// Supported commands:
  /// - `uci`
  /// - `isready`
  /// - `ucinewgame`
  /// - `position`
  /// - `go`
  /// - `stop`
  /// - `eval`
  /// - `quit`
  ///
  /// The returned list may contain zero or more response lines depending on
  /// the command.
  List<String> processCommand(String line) {
    final trimmed = line.trim();
    if (trimmed.isEmpty) return [];

    final tokens = trimmed.split(RegExp(r'\s+'));
    final command = tokens[0];

    switch (command) {
      case 'uci':
        return _handleUci();
      case 'isready':
        return _handleIsReady();
      case 'ucinewgame':
        return _handleUciNewGame();
      case 'position':
        _handlePosition(tokens);
        return [];
      case 'go':
        return _handleGo(tokens);
      case 'stop':
        return _handleStop();
      case 'eval':
        return _handleEval();
      case 'quit':
        return ['quit'];
      default:
        return [];
    }
  }

  List<String> _handleUci() {
    return [
      'id name $name',
      'id author $author',
      'uciok',
    ];
  }

  List<String> _handleIsReady() {
    return ['readyok'];
  }

  List<String> _handleUciNewGame() {
    _position = Chess.initial;
    return [];
  }

  void _handlePosition(List<String> tokens) {
    if (tokens.length < 2) return;

    if (tokens[1] == 'startpos') {
      _position = Chess.initial;
      final moveIndex = tokens.indexOf('moves', 2);
      if (moveIndex != -1) {
        _applyMoves(tokens.sublist(moveIndex + 1));
      }
      return;
    }

    if (tokens[1] == 'fen') {
      final fenParts = <String>[];
      var index = 2;
      while (index < tokens.length && tokens[index] != 'moves' && fenParts.length < 6) {
        fenParts.add(tokens[index]);
        index++;
      }
      if (fenParts.isEmpty) return;

      final fen = fenParts.join(' ');
      try {
        _position = Chess.fromSetup(Setup.parseFen(fen));
      } catch (e) {
        print('Invalid FEN: $fen - Error: $e');
        return;
      }

      if (index < tokens.length && tokens[index] == 'moves') {
        _applyMoves(tokens.sublist(index + 1));
      }
    }
  }

  void _applyMoves(List<String> moves) {
    for (final moveString in moves) {
      final move = Move.parse(moveString);
      if (move == null || !_position.isLegal(move)) {
        break;
      }
      _position = _position.play(move);
    }
  }

  List<String> _handleGo(List<String> tokens) {
    final depthMoves = _parseGoDepth(tokens) ?? _defaultSearchDepthMoves;
    final move = _selectBestMove(depthMoves: depthMoves);
    if (move == null) return ['bestmove 0000'];

    final ponderMove = _selectPonderMove(
      _position.play(move),
      depthMoves: _ponderSearchDepthMoves,
    );

    return [
      'bestmove ${move.uci} ponder ${ponderMove?.uci ?? move.uci}',
    ];
  }

  List<String> _handleStop() {
    return [];
  }

  List<String> _handleEval() {
    final fen = _position.fen;
    final eval = Evalution(fen, _position.turn);
    final score = eval.evaluate();
    return ['eval $score'];
  }

  static const int _defaultSearchDepthMoves = 10;
  static const int _defaultSearchWidth = 16;
  static const int _defaultCandidateMoveCount = 12;
  static const int _ponderSearchDepthMoves = 5;
  static const int _maxSearchPly = 4;

  int? _parseGoDepth(List<String> tokens) {
    final index = tokens.indexOf('depth');
    if (index != -1 && index + 1 < tokens.length) {
      return int.tryParse(tokens[index + 1]);
    }
    return null;
  }

  Move? _selectBestMove({int depthMoves = _defaultSearchDepthMoves}) {
    if (!_position.hasSomeLegalMoves) return null;

    final currentSide = _position.turn;
    final legalMoves = _collectLegalMoves(_position);
    if (legalMoves.isEmpty) return null;

    final candidateMoves = _prioritizedMoves(_position, legalMoves);
    var depthPly = depthMoves * 2;
    if (depthPly > _maxSearchPly) depthPly = _maxSearchPly;

    final bestCandidate = _bestMoveFrom(
      _position,
      candidateMoves,
      depthPly,
      currentSide,
    );

    if (bestCandidate != null &&
        _isFavorable(bestCandidate.score, currentSide)) {
      return bestCandidate.move;
    }

    final bestOverall = _bestMoveFrom(
      _position,
      legalMoves,
      depthPly,
      currentSide,
    );
    return bestOverall?.move ?? bestCandidate?.move;
  }

  Move? _selectPonderMove(Position position, {int depthMoves = _ponderSearchDepthMoves}) {
    var depthPly = depthMoves * 2;
    if (depthPly > 4) depthPly = 4;
    return _bestMoveFrom(
      position,
      _collectLegalMoves(position),
      depthPly,
      position.turn,
    )
        ?.move;
  }

  Move? _buildLegalMove(Position position, Square from, Square to) {
    if (position.board.pawns.has(from) && (to.rank == 0 || to.rank == 7)) {
      for (final promotion in [Role.queen, Role.rook, Role.bishop, Role.knight]) {
        final candidate = NormalMove(from: from, to: to, promotion: promotion);
        if (position.isLegal(candidate)) {
          return candidate;
        }
      }
      return null;
    }

    final candidate = NormalMove(from: from, to: to);
    return position.isLegal(candidate) ? candidate : null;
  }

  List<Move> _collectLegalMoves(Position position) {
    final moves = <Move>[];
    for (final entry in position.legalMoves.entries) {
      final from = entry.key;
      for (final to in entry.value.squares) {
        final move = _buildLegalMove(position, from, to);
        if (move != null && position.isLegal(move)) {
          moves.add(move);
        }
      }
    }
    return moves;
  }

  bool _isUnderAttack(Position position, Square square, Side side) {
    return position.board.attacksTo(square, side.opposite).isNotEmpty;
  }

  bool _isAttackingOpponent(Position position, Square square, Side side) {
    for (final target in position.board.bySide(side.opposite).squares) {
      if (position.board.attacksTo(target, side).has(square)) {
        return true;
      }
    }
    return false;
  }

  List<Move> _prioritizedMoves(Position position, List<Move> legalMoves) {
    final side = position.turn;
    final attackedSquares = position.board
        .bySide(side)
        .squares
        .where((square) => _isUnderAttack(position, square, side))
        .toSet();
    final attackingSquares = position.board
        .bySide(side.opposite)
        .squares
        .fold<Set<Square>>({}, (acc, target) {
      acc.addAll(position.board.attacksTo(target, side).squares);
      return acc;
    });

    final prioritized = legalMoves.where((move) {
      final from = move is NormalMove ? move.from : move.to;
      final isCapture = position.board.sideAt(move.to) == side.opposite;
      return attackedSquares.contains(from) ||
          attackingSquares.contains(from) ||
          isCapture;
    }).toList();

    if (prioritized.isNotEmpty) return prioritized;

    return _orderMoves(position, legalMoves, side)
        .take(_defaultCandidateMoveCount)
        .toList();
  }

  _MoveScore? _bestMoveFrom(
    Position position,
    List<Move> moves,
    int depthPly,
    Side rootSide,
  ) {
    if (moves.isEmpty) return null;

    double bestScore = double.negativeInfinity;
    Move? bestMove;
    for (final move in moves) {
      final child = position.play(move);
      final score = depthPly > 1
          ? -_search(child, depthPly - 1, double.negativeInfinity,
              double.infinity, rootSide)
          : -_evaluatePosition(child, rootSide);
      if (score > bestScore) {
        bestScore = score;
        bestMove = move;
      }
    }
    return bestMove == null ? null : _MoveScore(move: bestMove, score: bestScore);
  }

  double _search(
    Position position,
    int depthPly,
    double alpha,
    double beta,
    Side rootSide,
  ) {
    if (depthPly <= 0 || !position.hasSomeLegalMoves) {
      return _evaluatePosition(position, rootSide);
    }

    final moves = _collectLegalMoves(position);
    if (moves.isEmpty) {
      return _evaluatePosition(position, rootSide);
    }

    final orderedMoves = _orderMoves(position, moves, rootSide);
    final width = _searchWidthForDepth(depthPly);
    double best = double.negativeInfinity;
    for (final move in orderedMoves.take(width)) {
      final child = position.play(move);
      final score = -_search(child, depthPly - 1, -beta, -alpha, rootSide);
      if (score > best) best = score;
      if (score > alpha) alpha = score;
      if (alpha >= beta) break;
    }
    return best;
  }

  List<Move> _orderMoves(Position position, List<Move> moves, Side rootSide) {
    final scores = <_MoveScore>[];
    for (final move in moves) {
      final heuristic = _moveHeuristic(position, move, rootSide);
      scores.add(_MoveScore(move: move, score: heuristic));
    }
    scores.sort((a, b) => b.score.compareTo(a.score));
    return scores.map((entry) => entry.move).toList();
  }

  double _moveHeuristic(Position position, Move move, Side rootSide) {
    final from = move is NormalMove ? move.from : move.to;
    final isCapture = position.board.sideAt(move.to) == rootSide.opposite;
    double score = 0.0;
    if (_isUnderAttack(position, from, rootSide)) score += 10.0;
    if (_isAttackingOpponent(position, from, rootSide)) score += 8.0;
    if (isCapture) {
      final capturedRole = position.board.roleAt(move.to);
      score += 12.0 + _getPieceValue(capturedRole ?? Role.pawn);
    }
    if (move is NormalMove &&
        position.board.pawns.has(from) &&
        (move.to.rank == 0 || move.to.rank == 7)) {
      score += 6.0;
    }
    return score;
  }

  int _searchWidthForDepth(int depthPly) {
    if (depthPly <= 2) return 64;
    if (depthPly <= 4) return 18;
    if (depthPly <= 6) return 12;
    return _defaultSearchWidth;
  }

  bool _isFavorable(double score, Side side) {
    return side == Side.white ? score > 0 : score < 0;
  }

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
        return 0.0;
    }
  }

  double _evaluatePosition(Position position, Side rootSide) {
    final eval = Evalution(position.fen, position.turn);
    final score = eval.evaluate();
    return rootSide == Side.white ? score : -score;
  }
}
