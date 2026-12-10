import { describe, it, expect } from '@ohos/hypium';
import {
  MoveDirection,
  MoveResult,
  RandomSource,
  SlideResult,
  addRandomTile,
  createEmptyBoard,
  createInitialBoard,
  isGameOver,
  moveBoard,
  slideLine
} from '../main/ets/common/Game2048';

class SequenceRandom implements RandomSource {
  private values: number[];
  private index: number = 0;

  constructor(values: number[]) {
    this.values = values;
  }

  next(): number {
    const value: number = this.values[this.index % this.values.length];
    this.index++;
    return value;
  }
}

function countTiles(board: number[][]): number {
  let count: number = 0;
  for (let row: number = 0; row < board.length; row++) {
    for (let col: number = 0; col < board[row].length; col++) {
      if (board[row][col] !== 0) {
        count++;
      }
    }
  }
  return count;
}

export default function game2048Test() {
  describe('Game2048', () => {
    it('merges a full line only once', 0, () => {
      const result: SlideResult = slideLine([2, 2, 2, 2]);
      expect(result.line[0]).assertEqual(4);
      expect(result.line[1]).assertEqual(4);
      expect(result.line[2]).assertEqual(0);
      expect(result.line[3]).assertEqual(0);
      expect(result.gained).assertEqual(8);
    });

    it('keeps different adjacent values apart', 0, () => {
      const result: SlideResult = slideLine([2, 4, 2, 4]);
      expect(result.line[0]).assertEqual(2);
      expect(result.line[1]).assertEqual(4);
      expect(result.line[2]).assertEqual(2);
      expect(result.line[3]).assertEqual(4);
      expect(result.gained).assertEqual(0);
    });

    it('slides values together before merging', 0, () => {
      const result: SlideResult = slideLine([4, 0, 4, 4]);
      expect(result.line[0]).assertEqual(8);
      expect(result.line[1]).assertEqual(4);
      expect(result.line[2]).assertEqual(0);
      expect(result.line[3]).assertEqual(0);
      expect(result.gained).assertEqual(8);
    });

    it('moves the board to the left and scores merges', 0, () => {
      const board: number[][] = [
        [2, 2, 0, 0],
        [4, 4, 4, 0],
        [0, 0, 0, 2],
        [0, 0, 0, 0]
      ];
      const result: MoveResult = moveBoard(board, MoveDirection.LEFT, new SequenceRandom([0.1, 0.1]), false);
      expect(result.moved).assertTrue();
      expect(result.gained).assertEqual(12);
      expect(result.board[0][0]).assertEqual(4);
      expect(result.board[1][0]).assertEqual(8);
      expect(result.board[1][1]).assertEqual(4);
      expect(result.board[2][0]).assertEqual(2);
    });

    it('moves the board to the right', 0, () => {
      const board: number[][] = [
        [2, 2, 0, 0],
        [4, 4, 4, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0]
      ];
      const result: MoveResult = moveBoard(board, MoveDirection.RIGHT, new SequenceRandom([0.1, 0.1]), false);
      expect(result.moved).assertTrue();
      expect(result.gained).assertEqual(12);
      expect(result.board[0][3]).assertEqual(4);
      expect(result.board[1][3]).assertEqual(8);
      expect(result.board[1][2]).assertEqual(4);
    });

    it('moves the board up', 0, () => {
      const board: number[][] = [
        [2, 0, 0, 0],
        [2, 4, 0, 0],
        [4, 4, 2, 0],
        [0, 0, 2, 2]
      ];
      const result: MoveResult = moveBoard(board, MoveDirection.UP, new SequenceRandom([0.1, 0.1]), false);
      expect(result.moved).assertTrue();
      expect(result.gained).assertEqual(16);
      expect(result.board[0][0]).assertEqual(4);
      expect(result.board[0][1]).assertEqual(8);
      expect(result.board[0][2]).assertEqual(4);
      expect(result.board[0][3]).assertEqual(2);
    });

    it('moves the board down', 0, () => {
      const board: number[][] = [
        [2, 0, 0, 0],
        [2, 4, 0, 0],
        [4, 4, 2, 0],
        [0, 0, 2, 2]
      ];
      const result: MoveResult = moveBoard(board, MoveDirection.DOWN, new SequenceRandom([0.1, 0.1]), false);
      expect(result.moved).assertTrue();
      expect(result.gained).assertEqual(16);
      expect(result.board[3][0]).assertEqual(4);
      expect(result.board[3][1]).assertEqual(8);
      expect(result.board[3][2]).assertEqual(4);
      expect(result.board[3][3]).assertEqual(2);
    });

    it('does not spawn a tile when nothing moved', 0, () => {
      const board: number[][] = [
        [2, 4, 2, 4],
        [4, 2, 4, 2],
        [2, 4, 2, 4],
        [4, 2, 4, 2]
      ];
      const result: MoveResult = moveBoard(board, MoveDirection.LEFT, new SequenceRandom([0.1, 0.1]), true);
      expect(result.moved).assertFalse();
      expect(result.gameOver).assertTrue();
      expect(countTiles(result.board)).assertEqual(16);
    });

    it('detects that a board with an empty cell is not over', 0, () => {
      expect(isGameOver(createEmptyBoard())).assertFalse();
    });

    it('adds deterministic tiles', 0, () => {
      const board: number[][] = createEmptyBoard();
      const added: boolean = addRandomTile(board, new SequenceRandom([0.5, 0.1]));
      expect(added).assertTrue();
      expect(board[2][0]).assertEqual(2);

      const fourBoard: number[][] = createEmptyBoard();
      addRandomTile(fourBoard, new SequenceRandom([0.0, 0.95]));
      expect(fourBoard[0][0]).assertEqual(4);
    });

    it('creates an initial board with two tiles', 0, () => {
      const board: number[][] = createInitialBoard(new SequenceRandom([0.1, 0.1, 0.2, 0.1]));
      expect(countTiles(board)).assertEqual(2);
      expect(board[0][1]).assertEqual(2);
    });

    it('marks a board as won after creating 2048', 0, () => {
      const board: number[][] = [
        [1024, 1024, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0]
      ];
      const result: MoveResult = moveBoard(board, MoveDirection.LEFT, new SequenceRandom([0.1, 0.1]), false);
      expect(result.won).assertTrue();
      expect(result.board[0][0]).assertEqual(2048);
    });
  });
}
