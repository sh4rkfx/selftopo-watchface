import Toybox.Lang;
import Toybox.Test;

// #9-AC1 | Given the project with the smoke test | When the Monkey C unit tests run on the fenix7 simulator | Then the smoke test is reported as passed
(:test)
function smokeTestRuns(logger as Test.Logger) as Boolean {
    Test.assertEqual(1 + 1, 2);
    return true;
}
