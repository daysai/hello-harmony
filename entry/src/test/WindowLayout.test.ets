import { describe, it, expect } from '@ohos/hypium';
import { isWideLayout, landscapeBoardSide, readVp } from '../main/ets/common/WindowLayout';

export default function windowLayoutTest() {
  describe('WindowLayout', () => {
    it('reads numeric and string lengths', 0, () => {
      expect(readVp(360)).assertEqual(360);
      expect(readVp('812.5')).assertEqual(812.5);
      expect(readVp('wide')).assertEqual(0);
    });

    it('treats a wider window as landscape', 0, () => {
      expect(isWideLayout(800, 360)).assertEqual(true);
      expect(isWideLayout(360, 800)).assertEqual(false);
      expect(isWideLayout(400, 400)).assertEqual(false);
      expect(isWideLayout(0, 360)).assertEqual(false);
    });

    it('fits the landscape board beside the controls', 0, () => {
      const width = 800;
      const height = 360;
      const side = landscapeBoardSide(width, height);
      expect(side <= height - 48).assertEqual(true);
      expect(side + 230 + 40 <= width).assertEqual(true);
      expect(side >= 120).assertEqual(true);
    });
  });
}
