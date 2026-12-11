import { abilityDelegatorRegistry, Driver, ON, Component } from '@kit.TestKit';
import { Want } from '@kit.AbilityKit';
import { describe, it, expect } from '@ohos/hypium';

const BUNDLE_NAME = 'com.example.mytestapplication';
const WAIT_MS = 8000;
const KEYCODE_BACK = 2;
const KEYCODE_ENTER = 2054;

async function openEntry(driver: Driver): Promise<void> {
  const delegator = abilityDelegatorRegistry.getAbilityDelegator();
  const want: Want = {
    bundleName: BUNDLE_NAME,
    abilityName: 'EntryAbility',
    moduleName: 'entry'
  };
  await delegator.startAbility(want);
  await driver.delayMs(800);
  for (let step: number = 0; step < 4; step++) {
    const home: Component | undefined = await driver.findComponent(ON.id('home-game-link'));
    if (home !== undefined && home !== null) {
      return;
    }
    await driver.triggerKey(KEYCODE_BACK);
    await driver.delayMs(400);
  }
}

async function requireComponent(driver: Driver, id: string): Promise<Component> {
  const component = await driver.waitForComponent(ON.id(id), WAIT_MS);
  expect(component !== undefined && component !== null).assertTrue();
  return component;
}

async function requireText(driver: Driver, text: string): Promise<void> {
  const component = await driver.waitForComponent(ON.text(text), WAIT_MS);
  expect(component !== undefined).assertTrue();
}

async function tileSignature(driver: Driver): Promise<string> {
  const parts: string[] = [];
  for (let row: number = 0; row < 4; row++) {
    for (let col: number = 0; col < 4; col++) {
      const tile: Component | undefined = await driver.findComponent(ON.id(`tile-${row}-${col}`));
      parts.push(tile === undefined || tile === null ? '' : await tile.getText());
    }
  }
  return parts.join(',');
}

export default function appFlowTest() {
  describe('AppFlow', () => {
    it('opens the game from home and returns', 0, async () => {
      const driver = Driver.create();
      await openEntry(driver);
      const gameLink = await requireComponent(driver, 'home-game-link');
      await gameLink.click();
      await requireText(driver, '2048 方块');
      await requireComponent(driver, 'game-score');
      const before = await tileSignature(driver);
      const left = await requireComponent(driver, 'game-left');
      await left.click();
      await driver.delayMs(300);
      const up = await requireComponent(driver, 'game-up');
      await up.click();
      await driver.delayMs(300);
      const right = await requireComponent(driver, 'game-right');
      await right.click();
      await driver.delayMs(300);
      const down = await requireComponent(driver, 'game-down');
      await down.click();
      await driver.delayMs(300);
      const after = await tileSignature(driver);
      expect(after !== before).assertTrue();
      const restart = await requireComponent(driver, 'game-restart');
      await restart.click();
      await driver.delayMs(400);
      await requireComponent(driver, 'game-score');
      expect((await tileSignature(driver)) !== after).assertTrue();
      const back = await requireComponent(driver, 'game-back');
      await back.click();
      await requireComponent(driver, 'home-passcode-link');
    });

    it('rejects an empty or wrong passcode and accepts the secret', 0, async () => {
      const driver = Driver.create();
      await openEntry(driver);
      const passcodeLink = await requireComponent(driver, 'home-passcode-link');
      await passcodeLink.click();
      await requireText(driver, '等待口令');

      const submit = await requireComponent(driver, 'passcode-submit');
      await submit.click();
      await requireText(driver, '还没念口令呢，门当然不会开。');
      await requireText(driver, '大门紧锁');

      const retry = await requireComponent(driver, 'passcode-submit');
      await retry.click();
      await requireText(driver, '等待口令');

      const input = await requireComponent(driver, 'passcode-input');
      await input.inputText('芝麻开门');
      await driver.triggerKey(KEYCODE_ENTER);
      await requireText(driver, '口令不对，门纹丝不动。再想一想那句咒语？');

      const retryAgain = await requireComponent(driver, 'passcode-submit');
      await retryAgain.click();
      await requireText(driver, '等待口令');

      const inputAgain = await requireComponent(driver, 'passcode-input');
      await inputAgain.inputText('  芝麻开开开门  ');
      await driver.triggerKey(KEYCODE_ENTER);
      await requireText(driver, '大门已开启');
      await requireText(driver, '门开了！今天的惊喜已经在门口等你啦。');

      const back = await requireComponent(driver, 'password-back');
      await back.click();
      await requireComponent(driver, 'home-game-link');
    });
  });
}
