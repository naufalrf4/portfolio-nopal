import { expect, test } from 'bun:test';
import { readFileSync } from 'node:fs';
import {
  boardFor,
  evaluateTurn,
  flip,
  games,
  playerAlias,
  rounds,
  sprintHit,
  sprintMs,
  solved,
  type Game,
} from '@naufalrf/contracts/arcade';

test('the Admin scorer, practice simulator and edge share the canonical arcade rules', () => {
  const source = (file: string) => readFileSync(new URL(file, import.meta.url), 'utf8');
  for (const app of ['admin', '3d-astro'])
    expect(source(`../../../apps/${app}/packages/contracts/src/arcade.ts`)).toBe(
      source('../src/arcade.ts')
    );
});

test('public aliases keep names legible without markup, control characters or staff labels', () => {
  expect(playerAlias('   Ａda    8    ')).toBe('Ada 8');
  expect(playerAlias('Café 9')).toBe('Café 9');
  for (const name of [
    'a',
    'a'.repeat(19),
    'a\u202Ebc',
    'a\nb',
    'a@b.org',
    'a<script>',
    'Ａd-min',
    'nau_atdev',
    ' SYSTEM ',
  ])
    expect(playerAlias(name)).toBe('');
});

test('seeded games stay solvable, replay identically and respect the public ceilings', () => {
  const caps = { rush: 9000, echo: 5400, circuit: 6600, sprint: 21800 };
  expect(rounds).toBe(8);
  // Remember one shortest solution per board independently of the generator.
  const solve = new Map<string, string>([[solved, '']]);
  for (const [state, path] of solve) {
    for (let cell = 0; cell < 9; cell++) {
      const next = flip(state, cell);
      if (!solve.has(next)) solve.set(next, path + cell);
    }
  }
  expect(solve.size).toBe(512);
  for (const game of Object.keys(games) as Game[]) {
    for (let seed = 1; seed <= 128; seed++) {
      let state = seed;
      const pick = (max: number) => {
        state = (Math.imul(state, 1664525) + 1013904223) >>> 0;
        return Math.floor((state / 2 ** 32) * max);
      };
      let stats = { lives: 3, score: 0, streak: 0 };
      for (let round = 0; round < rounds; round++) {
        const board = boardFor(game, round, pick);
        if (game === 'rush') expect(board).toMatch(round ? /^[02]1[02]$/ : /^1[02]1$/);
        if (game === 'echo') {
          expect(board).toHaveLength(3 + Math.floor(round / 2));
          expect(board).not.toMatch(/(.)\1/);
        }
        let moves = board;
        if (game === 'sprint') {
          expect(board).toHaveLength(5 + Math.ceil(round / 2));
          expect(board).toMatch(/^1[0-4]+$/);
          expect(board).toContain('3');
          expect(board).toContain('4');
          expect(board.replace(/[34]/g, '')).not.toMatch(/02|20/);
          moves = board.replaceAll('4', '6');
        } else if (game === 'circuit') {
          moves = solve.get(board)!;
          expect(moves).toHaveLength(2 + Math.floor(round / 2));
        }
        const turn = { ...stats, game, board, round };
        const result = evaluateTurn(turn, moves);
        if (!result) throw new Error(`Rejected ${game} solution at seed ${seed}, round ${round}`);
        expect(evaluateTurn(turn, moves)).toEqual(result);
        expect(result.minimumMs).toBeGreaterThan(0);
        expect(result.done).toBe(round === rounds - 1);
        expect(result.round).toBe(round + 1);
        expect(result.lives).toBe(3);
        stats = result;
      }
      expect(stats.score).toBe(caps[game]);
    }
  }
});

test('Skyline Sprint checks lane, jump and slide at the gate and ends on the last life', () => {
  for (let move = 0; move < 9; move++) {
    for (let lane = 0; lane < 3; lane++)
      expect(sprintHit(String(lane), move)).toBe(lane === move % 3);
    expect(sprintHit('3', move)).toBe(move >= 3 && move < 6);
    expect(sprintHit('4', move)).toBe(move >= 6);
  }
  const turn = { game: 'sprint' as const, lives: 1, board: '10314', score: 0, streak: 0, round: 0 };
  for (const bad of ['', '1', '10', '1031', '10017', '103167', '1x', '109']) {
    expect(evaluateTurn(turn, bad)).toBeUndefined();
  }
  expect(evaluateTurn(turn, '100')).toMatchObject({
    done: true,
    lives: 0,
    score: 300,
    streak: 0,
    minimumMs: sprintMs(0) * 3 - 200,
  });
  expect(evaluateTurn(turn, '10317')).toMatchObject({
    done: false,
    lives: 1,
    score: 1400,
    streak: 4,
  });
});

test('Sprint accepts the gate that costs the last life and rejects every later input', () => {
  for (let round = 0; round < rounds; round++) {
    const board = boardFor('sprint', round, () => round % 2);
    const turn = { game: 'sprint' as const, board, round, lives: 1, score: 1000, streak: 4 };
    const clears = board.replaceAll('4', '6');
    for (let gate = 0; gate < board.length; gate++) {
      // Run in the centre to miss a side lane or pose, and left to miss the centre.
      const miss = board[gate] === '1' ? '0' : '1';
      const moves = clears.slice(0, gate) + miss;
      expect(evaluateTurn(turn, moves)).toEqual({
        round: round + 1,
        done: true,
        lives: 0,
        score: 1000 + gate * 400,
        streak: 0,
        minimumMs: sprintMs(round) * moves.length - 200,
      });
      expect(evaluateTurn(turn, moves + '1')).toBeUndefined();
    }
  }
});

test('a circuit picker outside the remaining cells fails before issuing a board', () => {
  expect(() => boardFor('circuit', 0, (limit) => limit)).toThrow(RangeError);
});

test('Sprint only issues courses for playable rounds', () => {
  for (const round of [-1, 0.5, rounds, NaN]) {
    expect(() => boardFor('sprint', round, () => 0)).toThrow(RangeError);
  }
});

test('a replay cannot add extra moves after the game ends', () => {
  const turn = { game: 'rush' as const, lives: 1, board: '101', score: 0, streak: 0, round: 0 };
  expect(evaluateTurn(turn, '0')).toMatchObject({ done: true, lives: 0, score: 0 });
  for (const input of ['', '01', '1', '9', '003', '1111', '1a0'])
    expect(evaluateTurn(turn, input)).toBeUndefined();
  expect(evaluateTurn({ ...turn, lives: 0 }, '101')).toBeUndefined();
  expect(evaluateTurn({ ...turn, round: rounds }, '101')).toBeUndefined();
  const board = flip(solved, 4);
  expect(evaluateTurn({ ...turn, game: 'circuit', board }, '444')).toBeUndefined();
});
