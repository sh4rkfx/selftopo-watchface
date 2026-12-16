import { readFileSync } from "node:fs";
import { inflateSync } from "node:zlib";
import { expect } from "vitest";
import { acTest } from "../testing/ac-test";

interface Image {
  width: number;
  height: number;
  /** Alpha of the pixel at x, y (0–255). */
  alpha: (x: number, y: number) => number;
}

/** Reads a non-interlaced 8-bit RGBA PNG, as written by make-fonts.swift. */
function readPng(path: URL): Image {
  const data = readFileSync(path);
  let offset = 8;
  let width = 0;
  let height = 0;
  const idat: Buffer[] = [];
  while (offset < data.length) {
    const length = data.readUInt32BE(offset);
    const type = data.toString("ascii", offset + 4, offset + 8);
    const body = data.subarray(offset + 8, offset + 8 + length);
    if (type === "IHDR") {
      width = body.readUInt32BE(0);
      height = body.readUInt32BE(4);
      expect([body[8], body[9], body[12]]).toEqual([8, 6, 0]);
    } else if (type === "IDAT") {
      idat.push(body);
    }
    offset += length + 12;
  }
  const raw = inflateSync(Buffer.concat(idat));
  const stride = width * 4;
  const pixels = Buffer.alloc(stride * height);
  for (let y = 0; y < height; y++) {
    const filter = raw[y * (stride + 1)]!;
    for (let i = 0; i < stride; i++) {
      const value = raw[y * (stride + 1) + 1 + i]!;
      const left = i >= 4 ? pixels[y * stride + i - 4]! : 0;
      const up = y > 0 ? pixels[(y - 1) * stride + i]! : 0;
      const upLeft = i >= 4 && y > 0 ? pixels[(y - 1) * stride + i - 4]! : 0;
      const predictors = [0, left, up, (left + up) >> 1, paeth(left, up, upLeft)];
      pixels[y * stride + i] = (value + predictors[filter]!) & 0xff;
    }
  }
  return { width, height, alpha: (x, y) => pixels[y * stride + x * 4 + 3]! };
}

function paeth(a: number, b: number, c: number): number {
  const p = a + b - c;
  const pa = Math.abs(p - a);
  const pb = Math.abs(p - b);
  const pc = Math.abs(p - c);
  return pa <= pb && pa <= pc ? a : pb <= pc ? b : c;
}

/** Cell of a character in a BMFont text file. */
function charCell(
  fnt: string,
  char: string,
): { x: number; y: number; width: number; height: number } {
  const line = fnt.split("\n").find((l) => l.startsWith(`char id=${char.charCodeAt(0)} `));
  const value = (key: string): number => Number(line?.match(new RegExp(`${key}=(\\d+)`))?.[1]);
  return { x: value("x"), y: value("y"), width: value("width"), height: value("height") };
}

acTest(
  "#39-AC1",
  {
    given: "the icon font icons14",
    when: "the heart glyph is read from its atlas",
    then: "its centre pixel is set and at least 40 % of its 14 × 14 cell is filled",
  },
  () => {
    const fnt = readFileSync(new URL("../../resources/fonts/icons14.fnt", import.meta.url), "utf8");
    const atlas = readPng(new URL("../../resources/fonts/icons14.png", import.meta.url));
    const cell = charCell(fnt, "I");
    expect(cell.width).toBe(14);
    let filled = 0;
    for (let y = 0; y < cell.height; y++) {
      for (let x = 0; x < cell.width; x++) {
        if (atlas.alpha(cell.x + x, cell.y + y) > 127) filled++;
      }
    }
    expect(atlas.alpha(cell.x + 7, cell.y + 7)).toBeGreaterThan(127);
    expect(filled / (cell.width * cell.height)).toBeGreaterThanOrEqual(0.4);
  },
);
