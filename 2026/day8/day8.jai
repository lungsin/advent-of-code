#import "Basic";
#import "Math";
#import "POSIX";
#import "String";

#import "input";

// pos is one based indexed
find_pos :: (seed: string, pos: int) -> u8 {
    while pos > seed.count {
        l := 1; r := 20_000_000;
        while l <= r {
            m := (l + r) >> 1;
            if seed.count + m * (m + 1) / 2 < pos then l = m + 1;
            else r = m - 1;
        }
        hi := seed.count + l * (l + 1) / 2;
        lo := hi - l + 1;
        assert(lo <= pos && pos <= hi);
        pos = (hi - pos + 1) + l - 1;
    }
    return seed[pos - 1];
}

main :: () {
    input := read_input_by_args();

    line := next_line(*input);
    _, _, seed := split_from_left(line, #char " ");
    start, length: int;
    scan2(next_line(*input), "Password start: %", *start);
    scan2(next_line(*input), "Password length: %", *length);

    res: [..]u8;
    array_reserve(*res, start + length);
    for seed array_add(*res, it);

    for step: 1..100 {
        i := step - 1;
        cnt := res.count;
        array_resize(*res, cnt + step);
        for j: 0..step - 1 {
            res[cnt + step - j - 1] = res[i + j];
        }
        if res.count > start + length - 1 break;
    }

    ans := NewArray(length, u8);
    for *ans it.* = find_pos(seed, start + it_index);
    print("Part 1: %\n", cast(string)ans);
    for *ans it.* = find_pos(seed, start + 100_000_000_000_000 + it_index);
    print("Part 2: %\n", cast(string)ans);
}
