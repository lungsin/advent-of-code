#import "Basic";
#import "POSIX";

PATTERN :: "roygbv";

main :: () {
    grid: [200][200]u8;
    r := 0;
    while scanf("%s", *grid[r]) != EOF {
        r += 1;
    }
    assert(r > 0);
    c := c_style_strlen(grid[0].data);

    is_ok :: (i: int, j: int, scope := #scope_caller) -> bool #expand {
        return i >= 0 && i < scope.r && j >= 0 && j < scope.c && scope.grid[i][j] == #char "#";
    }

    ans := 0;
    ans_rotated := 0;
    for i: 1..r - 1 {
        for j: 1..c - 1 {
            if !is_ok(i, j) continue;
            for k: 1..i {
                if is_ok(i - k, j) && is_ok(i, j - k) && is_ok(i - k, j - k) {
                    ans += 1;
                }
                for l: 1..j {
                    if is_ok(i - k, j - l) && is_ok(i - l, j + k) && is_ok(i - k - l, j - l + k) {
                        ans_rotated += 1;
                    }
                }
            }
        }
    }
    print("Part 1: %\n", ans);
    print("Part 2: %\n", ans_rotated + ans);
}
