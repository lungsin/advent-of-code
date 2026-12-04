#import "Basic";
#import "POSIX";
#import "String";

solve :: (s: string) -> int {
    for k: 1..s.count {
        last := copy_temporary_string(s);
        ok := true;
        for c, i: s {
            if c == #char "?" continue;
            lastc := *last[i % k];
            ok &&= c == lastc.* || lastc.* == #char "?";
            lastc.* = c;
            if !ok break;
        }
        if ok {
            return k;
        }
    }
    assert(false);
    return 0;
}
main :: () {
    buf: [100]u8;
    ans := 0;
    sb: String_Builder;
    while scanf("%s", *buf) != EOF {
        s := to_string(buf);
        ans += solve(s);
        append(*sb, s);
    }
    print("Part 1: %\n", ans);
    print("Part 2: %\n", solve(builder_to_string(*sb)));
}
