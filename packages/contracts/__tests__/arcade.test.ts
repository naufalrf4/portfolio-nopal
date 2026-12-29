import { expect, test } from 'bun:test';
import { readFileSync } from 'node:fs';
import {
  boardFor,
  evaluateTurn,
  flip,
  games,
  playerAlias,
  rounds,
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
  const caps = { rush: 4200, echo: 2700, circuit: 3300 };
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
          expect(board).toHaveLength(round + 3);
          expect(board).not.toMatch(/(.)\1/);
        }
        const moves = game === 'circuit' ? solve.get(board)! : board;
        if (game === 'circuit') expect(moves).toHaveLength(round + 2);
        const turn = { ...stats, game, board, round };
        const result = evaluateTurn(turn, moves)!;
        expect(result).toEqual(evaluateTurn(turn, moves));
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

test('a circuit picker outside the remaining cells fails before issuing a board', () => {
  expect(() => boardFor('circuit', 0, (limit) => limit)).toThrow(RangeError);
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
