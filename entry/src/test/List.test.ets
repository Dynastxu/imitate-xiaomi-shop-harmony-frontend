import localUnitTest from './LocalUnit.test';
import dataSourceTest from './DataSource.test';

export default function testsuite() {
  localUnitTest();
  dataSourceTest();
}
