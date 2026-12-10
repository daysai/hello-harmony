export const BOARD_SIZE: number = 4;
export const WIN_VALUE: number = 2048;

export enum MoveDirection {
  UP = 'up',
  DOWN = 'down',
  LEFT = 'left',
  RIGHT = 'right'
}

export interface RandomSource {
  next(): number;
}

export interface BoardPosition {
  row: number;
  col: number;
}

export interface SlideResult {
  line: number[];
  gained: number;
}

export interface MoveResult {
  board: number[][];
  gained: number;
  moved: boolean;
  won: boolean;
  gameOver: boolean;
}

class MathRandomSource implements RandomSource {
  next(): number {
    return Math.random();
  }
}

export function createEmptyBoard(): number[][] {
  const board: number[][] = [];
  for (let row: number = 0; row < BOARD_SIZE; row++) {
    const line: number[] = [];
    for (let col: number = 0; col < BOARD_SIZE; col++) {
      line.push(0);
    }
    board.push(line);
  }
  return board;
}

export function cloneBoard(board: number[][]): number[][] {
  const copy: number[][] = [];
  for (let row: number = 0; row < board.length; row++) {
    copy.push(board[row].slice());
  }
  return copy;
}

function nextTileValue(random: RandomSource): number {
  return random.next() < 0.9 ? 2 : 4;
}

export function addRandomTile(board: number[][], random: RandomSource): boolean {
  const empty: BoardPosition[] = [];
  for (let row: number = 0; row < BOARD_SIZE; row++) {
    for (let col: number = 0; col < BOARD_SIZE; col++) {
      if (board[row][col] === 0) {
        empty.push({ row: row, col: col });
      }
    }
  }
  if (empty.length === 0) {
    return false;
  }
  const rawIndex: number = Math.floor(random.next() * empty.length);
  const index: number = Math.min(Math.max(rawIndex, 0), empty.length - 1);
  const position: BoardPosition = empty[index];
  board[position.row][position.col] = nextTileValue(random);
  return true;
}

export function createInitialBoard(random: RandomSource = new MathRandomSource()): number[][] {
  const board: number[][] = createEmptyBoard();
  addRandomTile(board, random);
  addRandomTile(board, random);
  return board;
}

export function slideLine(line: number[]): SlideResult {
  const values: number[] = [];
  for (let index: number = 0; index < line.length; index++) {
    if (line[index] !== 0) {
      values.push(line[index]);
    }
  }

  const merged: number[] = [];
  let gained: number = 0;
  let index: number = 0;
  while (index < values.length) {
    if (index + 1 < values.length && values[index] === values[index + 1]) {
      const value: number = values[index] * 2;
      merged.push(value);
      gained += value;
      index += 2;
    } else {
      merged.push(values[index]);
      index++;
    }
  }
  while (merged.length < BOARD_SIZE) {
    merged.push(0);
  }
  return { line: merged, gained: gained };
}

function readLine(board: number[][], direction: MoveDirection, index: number): number[] {
  const line: number[] = [];
  for (let offset: number = 0; offset < BOARD_SIZE; offset++) {
    if (direction === MoveDirection.LEFT) {
      line.push(board[index][offset]);
    } else if (direction === MoveDirection.RIGHT) {
      line.push(board[index][BOARD_SIZE - 1 - offset]);
    } else if (direction === MoveDirection.UP) {
      line.push(board[offset][index]);
    } else {
      line.push(board[BOARD_SIZE - 1 - offset][index]);
    }
  }
  return line;
}

function writeLine(board: number[][], direction: MoveDirection, index: number, line: number[]): void {
  for (let offset: number = 0; offset < BOARD_SIZE; offset++) {
    if (direction === MoveDirection.LEFT) {
      board[index][offset] = line[offset];
    } else if (direction === MoveDirection.RIGHT) {
      board[index][BOARD_SIZE - 1 - offset] = line[offset];
    } else if (direction === MoveDirection.UP) {
      board[offset][index] = line[offset];
    } else {
      board[BOARD_SIZE - 1 - offset][index] = line[offset];
    }
  }
}

function linesEqual(left: number[], right: number[]): boolean {
  for (let index: number = 0; index < left.length; index++) {
    if (left[index] !== right[index]) {
      return false;
    }
  }
  return true;
}

export function containsValue(board: number[][], value: number): boolean {
  for (let row: number = 0; row < BOARD_SIZE; row++) {
    for (let col: number = 0; col < BOARD_SIZE; col++) {
      if (board[row][col] >= value) {
        return true;
      }
    }
  }
  return false;
}

export function isGameOver(board: number[][]): boolean {
  for (let row: number = 0; row < BOARD_SIZE; row++) {
    for (let col: number = 0; col < BOARD_SIZE; col++) {
      if (board[row][col] === 0) {
        return false;
      }
      if (col + 1 < BOARD_SIZE && board[row][col] === board[row][col + 1]) {
        return false;
      }
      if (row + 1 < BOARD_SIZE && board[row][col] === board[row + 1][col]) {
        return false;
      }
    }
  }
  return true;
}

export function moveBoard(board: number[][], direction: MoveDirection,
  random: RandomSource = new MathRandomSource(), spawnTile: boolean = true): MoveResult {
  const nextBoard: number[][] = createEmptyBoard();
  let moved: boolean = false;
  let gained: number = 0;

  for (let index: number = 0; index < BOARD_SIZE; index++) {
    const sourceLine: number[] = readLine(board, direction, index);
    const slideResult: SlideResult = slideLine(sourceLine);
    writeLine(nextBoard, direction, index, slideResult.line);
    gained += slideResult.gained;
    if (!linesEqual(sourceLine, slideResult.line)) {
      moved = true;
    }
  }

  if (moved && spawnTile) {
    addRandomTile(nextBoard, random);
  }

  return {
    board: nextBoard,
    gained: gained,
    moved: moved,
    won: containsValue(nextBoard, WIN_VALUE),
    gameOver: isGameOver(nextBoard)
  };
}
