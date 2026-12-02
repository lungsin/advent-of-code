#import "Basic";
#import "POSIX";

PATTERN :: "roygbv";

main :: () {
    chars: [2000]u8;
    scanf("%s", *chars);
    inst: string = to_string(chars);

    { // Part 1
        loc := 0;
        ans := 0;
        for c: inst {
            if PATTERN[loc] == c {
                ans += PATTERN.count;
                continue;
            }
            while PATTERN[loc] != c {
                loc = (loc + 1) % PATTERN.count;
                ans += 1;
            }
        }

        print("%\n", ans);
    }

    { // Part 2
        count: [256]int;
        for inst count[it] += 1;
        cur_loc := 0;
        ans := 0;
        for inst {
            for <1..PATTERN.count {
                next_loc := (cur_loc + it) % PATTERN.count;
                next_char := PATTERN[next_loc];
                if count[next_char] {
                    ans += it;
                    cur_loc = next_loc;
                    count[next_char] -= 1;
                    break;
                }
            }
        }
        print("%\n", ans);
    }
}
