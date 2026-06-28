import 'package:dartchess/dartchess.dart';
import 'package:rhombus_engine/evalution.dart';
import 'package:test/test.dart';

void main() {
  test('evaluate returns 1.0 when white has one extra pawn', () {
    final fen = '4k3/8/8/8/8/8/7P/4K3 w - - 0 1';
    final eval = Evalution(fen, Side.white);
    final score = eval.evaluate();
    expect(score, closeTo(1.0, 1e-9));
  });

  test('evaluate returns -4.0 when white has a rook and black has a queen', () {
    final fen = '3qk3/8/8/8/8/8/8/R3K3 w - - 0 1';
    final eval = Evalution(fen, Side.white);
    final score = eval.evaluate();
    expect(score, closeTo(-4.0, 1e-9));
  });

  test('evaluate returns 0.0 for a stalemate position', () {
    final fen = '7k/5Q2/6K1/8/8/8/8/8 b - - 0 1';
    final eval = Evalution(fen, Side.black);
    final score = eval.evaluate();
    expect(score, closeTo(0.0, 1e-9));
  });

  test('evaluate returns 0.0 for insufficient material (K vs K)', () {
    final fen = '4k3/8/8/8/8/8/8/4K3 w - - 0 1';
    final eval = Evalution(fen, Side.white);
    final score = eval.evaluate();
    expect(score, closeTo(0.0, 1e-9));
  });

  test('evaluate returns +infinity for a white checkmate', () {
    final fen = '7k/6Q1/6K1/8/8/8/8/8 b - - 0 1';
    final eval = Evalution(fen, Side.black);
    final score = eval.evaluate();
    expect(score, double.infinity);
  });

  test('evaluate returns -infinity for a black checkmate', () {
    final fen = '7K/6q1/6k1/8/8/8/8/8 w - - 0 1';
    final eval = Evalution(fen, Side.white);
    final score = eval.evaluate();
    expect(score, double.negativeInfinity);
  });
}
