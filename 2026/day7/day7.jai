#import "Basic";
#import "Math";
#import "POSIX";
#import "String";
#import "Hash_Table";

#import "input";
#import "gauss_elimination";

scan_pair :: (s: string) -> int, int {
    x, y: int;
    scan2(s, "%,%", *x, *y);
    return x, y;
}

main :: () {
    input := read_input_by_args();

    table: Table(string, int);
    id :: (s: string, c := #scope_caller) -> int #expand {
        found, id := table_find(*table, s);
        if found return id;
        id_ptr := table_set(*table, s, table.count);
        return id_ptr.*;
    }

    At :: struct {
        s : int;
        x : int;
        y : int;
    };

    From :: struct {
        s : int;
        t : int;
        dx : int;
        dy : int;
    };

    Between :: struct {
        s : int;
        a : int;
        b : int;
    };

    ats : [..]At;
    froms : [..]From;
    betweens : [..]Between;

    while input.count {
        line := next_line(*input);

        if contains(line, "at") {
            _, s, rest := split_from_left(line, " is at ");
            x, y := scan_pair(rest);
            array_add(*ats, {id(s), x, y});
        } else if contains(line, "from") {
            _, s, rest := split_from_left(line, " is ");
            _, delta_str, t := split_from_left(rest, " from ");
            x, y := scan_pair(delta_str);
            array_add(*froms, {id(s), id(t), x, y});
        } else if contains(line, "between") {
            _, s, rest := split_from_left(line, " is between ");
            _, a, b := split_from_left(rest, " and ");
            array_add(*betweens, {id(s), id(a), id(b)});
        } else {
            assert(false);
        }
    }

    // One unknown per location; x and y coordinates are solved independently.
    n_cols := table.count;
    Ax: [..][]float64;
    Ay: [..][]float64;
    bx: [..]float64;
    by: [..]float64;

    add_row :: (coefs: [] struct {col: int; v: float64;}, vx: float64, vy: float64) #expand {
        rx := NewArray(n_cols, float64);
        ry := NewArray(n_cols, float64);
        for coefs {
            rx[it.col] += it.v;
            ry[it.col] += it.v;
        }
        array_add(*Ax, rx);
        array_add(*Ay, ry);
        array_add(*bx, vx);
        array_add(*by, vy);
    }

    // s = (x, y)
    for ats add_row(.[.{it.s, 1}], xx it.x, xx it.y);
    // s - t = (dx, dy)
    for froms add_row(.[.{it.s, 1}, .{it.t, -1}], xx it.dx, xx it.dy);
    // 2s - a - b = 0
    for betweens add_row(.[.{it.s, 2}, .{it.a, -1}, .{it.b, -1}], 0, 0);

    rank_x, sol_x := gauss_elimination(Ax, bx);
    rank_y, sol_y := gauss_elimination(Ay, by);
    assert(rank_x >= 0 && rank_y >= 0);

    shovel := id("SHOVEL");
    print("SHOVEL: %,%\n", cast(int) floor(sol_x[shovel] + 0.5), cast(int) floor(sol_y[shovel] + 0.5));
    x_id := id("X");
    print("X: %,%\n", cast(int) floor(sol_x[x_id] + 0.5), cast(int) floor(sol_y[x_id] + 0.5));
}
