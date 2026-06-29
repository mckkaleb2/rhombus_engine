import 'package:dartchess/dartchess.dart';
import 'package:rhombus_engine/rhombus_engine.dart';
import 'package:test/test.dart';

void main() {
  test('responds to uci', () {
    final engine = Engine();
    expect(engine.processCommand('uci'), [
      'id name Rhombus Engine',
      'id author Kaleb McKinney',
      'uciok',
    ]);
  });

  test('isready returns readyok', () {
    final engine = Engine();
    expect(engine.processCommand('isready'), ['readyok']);
  });

  test('ucinewgame resets state after moves', () {
    final engine = Engine();
    engine.processCommand('position startpos moves e2e4');
    expect(engine.position.fen.contains(' b '), isTrue);
    engine.processCommand('ucinewgame');
    expect(engine.position.fen, Chess.initial.fen);
  });

  test('position startpos moves e2e4 updates the board', () {
    final engine = Engine();
    engine.processCommand('position startpos moves e2e4');
    expect(engine.position.fen, contains('4P3'));
    expect(engine.position.fen, contains(' b '));
  });

  test('go returns a bestmove with ponder', () {
    final engine = Engine();
    engine.processCommand('position startpos');
    final response = engine.processCommand('go');
    expect(response, hasLength(1));
    expect(response.first, startsWith('bestmove '));
    expect(response.first, contains(' ponder '));

    final tokens = response.first.split(' ');
    expect(tokens.length, greaterThanOrEqualTo(4));
    expect(tokens[0], 'bestmove');
    expect(tokens[2], 'ponder');
    expect(tokens[1].length >= 4, isTrue);
    expect(tokens[3].length >= 4, isTrue);
  });
}
