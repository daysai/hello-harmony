import localUnitTest from './LocalUnit.test';
import game2048Test from './Game2048.test';
import passcodeTest from './Passcode.test';
import windowLayoutTest from './WindowLayout.test';

export default function testsuite() {
  localUnitTest();
  game2048Test();
  passcodeTest();
  windowLayoutTest();
}
