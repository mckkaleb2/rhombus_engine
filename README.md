## About the project
A simple chess engine written in Dart that implements basic UCI protocols, and works with [Cute Chess](https://github.com/cutechess/cutechess) so you can play against it. It seems to play at about the 500 or 600 elo level (based on analysis of games by Stockfish), and does not follow any openings.

This project made use of lichess.org's dartchess library to determine legal moves and track piece positions.

The primary purpose of this project was to learn about how chess engines work for curisosity's sake and to practice working with agents. As such, much of the code in the project was written by AI, however the evaluation algorithm was hand written by me. I worked on this project over the course of a week.

The engine selects moves by first identifying and pieces that are under attack, or being attacked and considering moves with those pieces. 
If no pieces are under attack, or no moves with those pieces evaluate to a winning position at a move depth of 10, the engine moves on to other legal moves, scanning from the a1 square.
Due to the way it scans for moves, it often prefers moves that are on the left side of the board (from white's perspective). 
To encourage the engine to develop pieces towards the center, I assigned each square on the board a multiplier for each piece ranging from 0.5 to 3.0. I chose these values arbitrarily. 
The engine values material and square multipliers when evaluating the position, so the multipliers are somewhat effective in getting the engine to make principled moves, though it does not seem to care much about king safety.
The engine will also hang pieces that are on the sides of the board quite frequently if it can move a different piece to a high-multiplier square.  

## Build and run
To build the project, clone the repository and ensure you have the Dart SDK installed.
Then, from the root of the project, run 
`dart pub get` and `dart build cli` to build an executable or run `dart run` to run the project.