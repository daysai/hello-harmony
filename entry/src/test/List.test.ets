import localUnitTest from './LocalUnit.test';
import game2048Test from './Game2048.test';
import passcodeTest from './Passcode.test';

export default function testsuite() {
  localUnitTest();
  game2048Test();
  passcodeTest();
}
