import Toybox.Lang;

// Reduces the Body Battery history to half-hour points for the mountain.
module History {
    const BUCKET_SECONDS = 1800;
    const BUCKETS_PER_DAY = 48;

    // samples: [[epochSeconds, value?], …] in any order. Returns [[bucketIndex 0–47, average], …]
    // in ascending order, with only buckets that hold at least one valid sample. Samples before
    // midnight, after now, null or outside 0–100 are dropped. Averages are rounded half up.
    function bucket(samples as Array<Array>, midnight as Number, now as Number) as Array<Array> {
        var sums = [] as Array<Number>;
        var counts = [] as Array<Number>;
        for (var i = 0; i < BUCKETS_PER_DAY; i++) {
            sums.add(0);
            counts.add(0);
        }
        for (var i = 0; i < samples.size(); i++) {
            var time = samples[i][0] as Number?;
            var value = Rules.sanitize(samples[i][1] as Number?);
            if (time == null || value == null || time < midnight || time > now) {
                continue;
            }
            var index = (time - midnight) / BUCKET_SECONDS;
            if (index >= BUCKETS_PER_DAY) {
                index = BUCKETS_PER_DAY - 1;
            }
            sums[index] += value;
            counts[index] += 1;
        }
        var result = [];
        for (var i = 0; i < BUCKETS_PER_DAY; i++) {
            var count = counts[i];
            if (count > 0) {
                result.add([i, (2 * sums[i] + count) / (2 * count)]);
            }
        }
        return result;
    }
}
