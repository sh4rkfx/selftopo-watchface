import Toybox.Lang;
import Toybox.Test;

// Midnight of an arbitrary day in epoch seconds.
const H_MIDNIGHT = 1797379200;
const H_END_OF_DAY = H_MIDNIGHT + 86400 - 1;

function bucketIndexAt(buckets as Array<Array>, position as Number) as Number {
    return cell(buckets, position, 0);
}
// Element [row][column] of a list of number pairs, typed for strict checking.
function cell(rows as Array<Array>, row as Number, column as Number) as Number {
    return rows[row][column] as Number;
}


// #17-AC1 | Given a full day of samples every 5 minutes with value 60 | When the history is bucketed | Then there are 48 buckets, each with the value 60
(:test)
function bucketFullDay(logger as Test.Logger) as Boolean {
    var samples = [];
    for (var i = 0; i < 288; i++) {
        samples.add([H_MIDNIGHT + i * 300, 60]);
    }
    var buckets = History.bucket(samples, H_MIDNIGHT, H_END_OF_DAY);
    Test.assertEqual(buckets.size(), 48);
    for (var i = 0; i < 48; i++) {
        Test.assertEqual(cell(buckets, i, 0), i);
        Test.assertEqual(cell(buckets, i, 1), 60);
    }
    return true;
}

// #17-AC2 | Given a null sample and a sample of 40 in the same half hour | When the history is bucketed | Then there is one bucket with the value 40
(:test)
function bucketDropsNulls(logger as Test.Logger) as Boolean {
    var t = H_MIDNIGHT + 3600;
    var buckets = History.bucket([[t, null], [t + 60, 40]], H_MIDNIGHT, H_END_OF_DAY);
    Test.assertEqual(buckets.size(), 1);
    Test.assertEqual(cell(buckets, 0, 1), 40);
    return true;
}

// #17-AC3 | Given only samples below 0 or above 100 | When the history is bucketed | Then there are no buckets
(:test)
function bucketDropsOutOfRange(logger as Test.Logger) as Boolean {
    var t = H_MIDNIGHT + 3600;
    Test.assertEqual(History.bucket([[t, -1], [t + 60, 120]], H_MIDNIGHT, H_END_OF_DAY).size(), 0);
    return true;
}

// #17-AC4 | Given no samples | When the history is bucketed | Then there are no buckets
(:test)
function bucketEmpty(logger as Test.Logger) as Boolean {
    Test.assertEqual(History.bucket([], H_MIDNIGHT, H_END_OF_DAY).size(), 0);
    return true;
}

// #17-AC5 | Given the time 00:10 and samples from yesterday 23:00 to 23:59 | When the history is bucketed | Then there are no buckets
(:test)
function bucketJustAfterMidnight(logger as Test.Logger) as Boolean {
    var samples = [];
    for (var t = H_MIDNIGHT - 3600; t < H_MIDNIGHT; t += 300) {
        samples.add([t, 55]);
    }
    Test.assertEqual(History.bucket(samples, H_MIDNIGHT, H_MIDNIGHT + 600).size(), 0);
    return true;
}

// #17-AC6 | Given a history whose first sample is at 06:00 | When the history is bucketed | Then the first bucket has the index 12
(:test)
function bucketStartsLate(logger as Test.Logger) as Boolean {
    var samples = [[H_MIDNIGHT + 8 * 3600, 70], [H_MIDNIGHT + 6 * 3600, 80]];
    var buckets = History.bucket(samples, H_MIDNIGHT, H_END_OF_DAY);
    Test.assertEqual(bucketIndexAt(buckets, 0), 12);
    return true;
}

// #17-AC7 | Given the time 18:00 and a last sample at 16:50 | When the history is bucketed | Then the last bucket has the index 33
(:test)
function bucketEndsEarly(logger as Test.Logger) as Boolean {
    var samples = [[H_MIDNIGHT + 16 * 3600 + 50 * 60, 30], [H_MIDNIGHT + 10 * 3600, 50]];
    var buckets = History.bucket(samples, H_MIDNIGHT, H_MIDNIGHT + 18 * 3600);
    Test.assertEqual(bucketIndexAt(buckets, buckets.size() - 1), 33);
    return true;
}

// #17-AC8 | Given the samples 40 and 41 in the same half hour | When the history is bucketed | Then the bucket value is the rounded average 41
(:test)
function bucketRoundsAverage(logger as Test.Logger) as Boolean {
    var t = H_MIDNIGHT + 3600;
    var buckets = History.bucket([[t, 40], [t + 60, 41]], H_MIDNIGHT, H_END_OF_DAY);
    Test.assertEqual(cell(buckets, 0, 1), 41);
    return true;
}
