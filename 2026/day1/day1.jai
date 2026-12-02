#import "POSIX";
#import "Basic";
#import "IntroSort";

PairInt :: struct {
    first: int;
    second: int;
}

compare_int :: (a: int, b: int) -> int {
    if a < b return -1;
    if a > b return 1;
    return 0;
}

compare :: (a: PairInt, b: PairInt) -> int {
    cmp_first := compare_int(a.first, b.first);
    if cmp_first return cmp_first;
    return compare_int(a.second, b.second);
}

main :: () {
    freq: [1000]int;
    nums: [..]PairInt;

    num: int;
    while scanf("%lld", *num) != EOF {
        if freq[num] == 0 array_add(*nums, .{0, num});
        freq[num] += 1;
    }

    for *nums it.*.first = freq[it.*.second];

    intro_sort(nums, compare);

    a := nums[nums.count - 1];
    b := nums[nums.count - 2];
    c := nums[nums.count - 3];

    print_pair :: (x: PairInt) {
        print("% %\n", x.first, x.second);
    }
    print_pair(a);
    print_pair(b);
    print_pair(c);

    print("Three most often: %\n", a.second * b.second * c.second);
    print("Three least often: %\n", nums[0].second * nums[1].second * nums[2].second);
}
