export const SECRET_PHRASE: string = '芝麻开开开门';

export enum PasscodeResult {
  EMPTY = 'empty',
  SUCCESS = 'success',
  FAILURE = 'failure'
}

export function checkPasscode(input: string): PasscodeResult {
  const normalized: string = input.trim();
  if (normalized.length === 0) {
    return PasscodeResult.EMPTY;
  }
  return normalized === SECRET_PHRASE ? PasscodeResult.SUCCESS : PasscodeResult.FAILURE;
}
