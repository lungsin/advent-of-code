#import "Basic";
#import "Math";

// solves linear equation
// Ax = b
// data stored on A and b are destroyed.
// Returns the rank of A and a solution x (free variables set to 0).
// Returns rank -1 if the system is inconsistent.
gauss_elimination :: (A: [][]float64, b: []float64, eps: float64 = 0.000000001) -> int, []float64 {
    n := A.count;
    assert(A.count == b.count);
    m := ifx n then A[0].count else 0;
    for A assert(it.count == m);

    // Column index of the pivot for each pivot row.
    pivot_col := NewArray(n, int, initialize = false,, temp);

    rank := 0;
    for c: 0..m - 1 {
        if rank == n break;

        // Partial pivoting: pick the row with the largest magnitude.
        br := -1;
        best := eps;
        for r: rank..n - 1 {
            v := abs(A[r][c]);
            if v > best {
                best = v;
                br = r;
            }
        }
        if br == -1 continue;

        swap(*A[br], *A[rank]);
        swap(*b[br], *b[rank]);

        // Normalize pivot row.
        bv := A[rank][c];
        for bc: c..m - 1 A[rank][bc] /= bv;
        b[rank] /= bv;

        // Eliminate column c from all other rows (reduced row echelon form).
        for r: 0..n - 1 {
            if r == rank continue;
            f := A[r][c];
            if f == 0 continue;
            for bc: c..m - 1 A[r][bc] -= f * A[rank][bc];
            b[r] -= f * b[rank];
        }

        pivot_col[rank] = c;
        rank += 1;
    }

    // Zero rows must have zero rhs, otherwise there is no solution.
    for r: rank..n - 1 {
        if abs(b[r]) > eps return -1, .[];
    }

    x := NewArray(m, float64);
    for r: 0..rank - 1 x[pivot_col[r]] = b[r];
    return rank, x;
}
