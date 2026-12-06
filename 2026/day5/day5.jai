#import "Basic";
#import "POSIX";
#import "IntroSort";
#import "String";

append :: (n: int, a: int) -> int { 
    ans := n * 10 + a;
    return ifx ans > 9999 n else ans;
}

mul :: (n: int, a : int) -> int { 
    ans := n * a;
    return ifx ans > 9999 n else ans;
}

div :: (n: int, a : int) -> int {
    return n / a;
}

replace :: (n: int, a: int, b: int) -> int {
    if (n == 0 && a == 0) return b;
    ans := 0;
    tens := 1;
    while n > 0 {
        c := n % 10;
        if (c == a) c = b;
        ans += tens * c;
        n /= 10;
        tens *= 10;
    }
    return ans;
}

oct :: (n: int) -> int {
    ans := 0;
    tens := 1;
    while (n > 0) {
        ans += (n % 8) * tens;
        n /= 8;
        tens *= 10;
    }
    return ifx ans > 9999 n else ans;
}

bksp :: (n : int) -> int {
    return n / 10;
}

Op :: #type (int) -> int;

// [9] [*9] [/2] [1->9] [oct] [bksp]
SAMPLE :: Op.[
    (n: int) -> int { return append(n, 9); },
    (n: int) -> int { return mul(n, 9); },
    (n: int) -> int { return div(n, 2); },
    (n: int) -> int { return replace(n, 1, 9); },
    (n: int) -> int { return oct(n); },
    (n: int) -> int { return bksp(n); },
];

// [1->9] [7] [9] [*5] [bksp] [*9] [oct] [/3] [0->4]
OPS :: Op.[
    (n: int) -> int { return replace(n, 1, 9); },
    (n: int) -> int { return append(n, 7); },
    (n: int) -> int { return append(n, 9); },
    (n: int) -> int { return mul(n, 5); },
    (n: int) -> int { return bksp(n); },
    (n: int) -> int { return mul(n, 9); },
    (n: int) -> int { return oct(n); },
    (n: int) -> int { return div(n, 3); },
    (n: int) -> int { return replace(n, 0, 4); },
];

solve_rec :: (ops : []Op, ans : *[10000]int, cur := 0, max_depth := 3) {
    if (ans.*[cur]) return;
    ans.*[cur] = 1;
    if (max_depth == 0) return;
    for op : ops {
        nxt := op(cur);
        solve_rec(ops, ans, nxt, max_depth - 1);
    }
}

solve :: (ops : []Op, max_depth := 3) -> int {
    ans : [10000]int;
    solve_rec(ops, *ans, max_depth = max_depth);
    sum := 0;
    for ans if it sum += it_index;
    return sum;
}

main :: () {
    print("Sample: %\n", solve(SAMPLE));
    print("Part 1: %\n", solve(OPS));
    print("Sample: %\n", solve(SAMPLE, 99999));
    print("Part 2: %\n", solve(OPS, 99999));
}
