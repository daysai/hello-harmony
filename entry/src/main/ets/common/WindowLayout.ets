export function readVp(value: number | string): number {
  if (typeof value === 'number' && Number.isFinite(value)) {
    return value;
  }
  if (typeof value === 'string') {
    const parsed = Number.parseFloat(value);
    return Number.isFinite(parsed) ? parsed : 0;
  }
  return 0;
}

export function isWideLayout(width: number, height: number): boolean {
  return width > 0 && height > 0 && width > height;
}

export function landscapeBoardSide(width: number, height: number): number {
  const byHeight = height - 48;
  const byWidth = width - 40 - 230;
  if (!(byHeight > 0) || !(byWidth > 0)) {
    return 120;
  }
  const side = Math.min(byHeight, byWidth);
  return side < 120 ? 120 : side;
}
