import 'package:dartchess/dartchess.dart';
import 'package:rhombus_engine/evalution.dart';

class Engine {
  static const String name = 'Rhombus Engine';
  static const String author = 'Kaleb McKinney';

  Position _position = Chess.initial;

  Engine();

  Position get position => _position;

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
        return _handleGo();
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

  List<String> _handleGo() {
    final move = _selectBestMove();
    final bestMove = move?.uci ?? '0000';
    return ['bestmove $bestMove'];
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

  Move? _selectBestMove() {
    if (!_position.hasSomeLegalMoves) return null;

    for (final entry in _position.legalMoves.entries) {
      final from = entry.key;
      for (final to in entry.value.squares) {
        final move = _buildLegalMove(from, to);
        if (move != null && _position.isLegal(move)) {
          return move;
        }
      }
    }

    return null;
  }

  Move? _buildLegalMove(Square from, Square to) {
    if (_position.board.pawns.has(from) && (to.rank == 0 || to.rank == 7)) {
      for (final promotion in [Role.queen, Role.rook, Role.bishop, Role.knight]) {
        final candidate = NormalMove(from: from, to: to, promotion: promotion);
        if (_position.isLegal(candidate)) {
          return candidate;
        }
      }
      return null;
    }

    final candidate = NormalMove(from: from, to: to);
    return _position.isLegal(candidate) ? candidate : null;
  }
}
