import { describe, it, expect } from '@ohos/hypium';
import { PasscodeResult, SECRET_PHRASE, checkPasscode } from '../main/ets/common/Passcode';

export default function passcodeTest() {
  describe('Passcode', () => {
    it('accepts the secret phrase', 0, () => {
      expect(SECRET_PHRASE).assertEqual('芝麻开开开门');
      expect(checkPasscode('芝麻开开开门')).assertEqual(PasscodeResult.SUCCESS);
    });

    it('ignores surrounding whitespace', 0, () => {
      expect(checkPasscode('  芝麻开开开门  ')).assertEqual(PasscodeResult.SUCCESS);
    });

    it('rejects a wrong phrase', 0, () => {
      expect(checkPasscode('芝麻开门')).assertEqual(PasscodeResult.FAILURE);
      expect(checkPasscode('芝麻开开门')).assertEqual(PasscodeResult.FAILURE);
    });

    it('reports an empty phrase', 0, () => {
      expect(checkPasscode('')).assertEqual(PasscodeResult.EMPTY);
      expect(checkPasscode('   ')).assertEqual(PasscodeResult.EMPTY);
    });
  });
}
