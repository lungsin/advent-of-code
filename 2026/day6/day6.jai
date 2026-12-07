#import "Basic";
#import "Math";
#import "POSIX";
#import "String";
#import "Hash_Table";

#import "ring_queue";

adj: [3000][..]int;

Coord :: struct {
    x, y: int;
}

find_dist_from :: (from: int) -> []int {
    q: RingQueue(int, 1 << 12);
    dist := NewArray(3000, int);

    queue_push(*q, from);
    dist[from] = 1;
    while queue_size(*q) {
        u := queue_pop_value(*q);
        for v: adj[u] {
            if dist[v] continue;
            dist[v] = dist[u] + 1;
            queue_push(*q, v);
        }
    }

    return dist;
}

recover_grid :: () -> []Coord {
    corners: [..]int;
    for u: 0..3000 - 1 {
        degree_u := adj[u].count;
        if degree_u == 2 array_add(*corners, u);
    }

    assert(corners.count == 4);
    dists: [2][]int;
    same_side_corners: [2]int;
    same_side_corners[0] = corners[0];
    for u: array_view(corners, 1) {
        dist := find_dist_from(u);
        _, v := array_max(dist);
        if v != corners[0] {
            same_side_corners[1] = u;
            dists[1] = dist;
            break;
        }
    }
    dists[0] = find_dist_from(corners[0]);

    coord := NewArray(3000, Coord);
    for u: 0..3000 - 1 {
        if adj[u].count == 0 continue;
        c := dists[1][corners[0]] - 1;
        d1 := dists[0][u] - 1; // x + y
        d2 := dists[1][u] - 1; // x - y + c
        coord[u] = .{x = (d1 + d2 - c) / 2, y = (d1 - d2 + c) / 2};
    }
    return coord;
}

array_max :: (array: []$T) -> T, s64 {
    assert(array.count > 0);
    ans: T = ---;
    ans_it: int = ---;
    for array if !it_index || ans < it {
            ans = it;
            ans_it = it_index;
        }
    return ans, ans_it;
}

main :: () {
    buf: [64]u8;
    while scanf("%s", *buf) != EOF {
        line := buf.data;
        consumed := 0;
        u: int;
        // printf("%s\n", line);
        sscanf(line, "%d-%n", *u, *consumed);
        line += consumed;

        add_edge :: (u: int, v: int) #expand {
            // print("add_edge % %\n", u, v);
            array_add_if_unique(*adj[u], v);
            array_add_if_unique(*adj[v], u);
        }

        v: int;
        while sscanf(line, "%d%n", *v, *consumed) == 1 {
            line += consumed;
            if line.* line += 1;
            add_edge(u, v);
        }
    }

    nodes: [..]int;
    for adj if it.count array_add(*nodes, it_index);

    {
        corners: [..]int;
        for u: nodes {
            degree_u := adj[u].count;
            if degree_u == 2 array_add(*corners, u);
        }

        assert(corners.count == 4);
        dists: [..][]int;
        for u: corners {
            dist := find_dist_from(u);
            array_add(*dists, dist);
        }
        // print("%\n", dists);
        assert(dists.count == 4);

        dist_min := array_copy(dists[0]);
        for dist, i: dists {
            if i == 0 continue;
            for dist {
                dist_min[it_index] = min(dist_min[it_index], it);
            }
        }

        _, center := array_max(dist_min);
        print("%\n", center);
    }

    coords := recover_grid();
    grid: [60][60]int;
    for u: nodes {
        using coords[u]
        grid[x][y] = u;
    }

    n := sqrt(nodes.count.(float64)).(int);
    c1 := Vector2.{xx coords[1].x, xx coords[1].y};
    c2 := Vector2.{xx coords[2].x, xx coords[2].y};
    c3 := Vector2.{xx coords[3].x, xx coords[3].y};
    // inputs
    INPUT :: "SAMPLE";
    #if INPUT == "SAMPLE" {
        C1 := Vector2.{11, 20};
        C2 := Vector2.{10, 22};
        C3 := Vector2.{12, 20};
        TARGET := 7;
    } else {
        C1 := Vector2.{47, 30};
        C2 := Vector2.{29, 59};
        C3 := Vector2.{56, 35};
        TARGET := 2026;
    }

    c21 := c2 - c1;
    C21 := C2 - C1;
    c32 := c3 - c2;
    C32 := C3 - C2;
    // DX * c21.x + DY * c21.y = C21
    // DX * c32.x + DY * c32.y = C32
    DX := (C32 * c21.y - C21 * c32.y) / (c32.x * c21.y - c21.x * c32.y);
    DY := (C21 - c21.x * DX) / c21.y;

    print_coord :: (u: int, sc) #expand {
        using sc;
        target := Vector2.{xx coords[u].x, xx coords[u].y};
        dtarget := target - c1;
        print("%\n", dtarget.x * DX + dtarget.y * DY + C1);
    }
    print_coord(1);
    print_coord(2);
    print_coord(3);
    print_coord(TARGET);
}
