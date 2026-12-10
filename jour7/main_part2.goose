import std;
import os;
import dictionary;
const P: u64 = (1 << 31) - 1;

enum Instru { From { dx: i64, dy: i64, node_from: u64, node_to: u64 }, Between { node_from1: u64, node_from2: u64 , node_to: u64}}

enum Option<T> { None, Some { value: T } }
fn main(){
    let filename = "jour7/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    var name_to_node = dictionary<const u8[:], u64> {};
    var instrus : Instru..[>..] = [];
    var i: u64=0;
    let degrees: u64[>..] = [];
    let node_coords: Option<i64[2]>[>..] = [];
    each_split(out,'\n'){ l=>
        let ws = words(trim(l));
        const name_node_to = 0;
        const choose_word = 2;
        let node_to = name_to_node.get_or_insert(ws[name_node_to],name_to_node.count as u64);
        match ws[choose_word][0]{
            'a'=> { //at
                const coord=3;
                let split_coord = split(ws[coord],',');
                let x = parse_int(split_coord[0]);
                let y = parse_int(split_coord[1]);
                node_coords.push_n(Option<i64[2]>.None, name_to_node.count - node_coords.len);
                node_coords[node_to] = Option<i64[2]>.Some{value: [x,y]};
            },
            'b'=> { //between
                const name_node_from1 = 3;
                const name_node_from2 = 5;
                let node_from1 = name_to_node.get_or_insert(ws[name_node_from1],name_to_node.count as u64);
                let node_from2 = name_to_node.get_or_insert(ws[name_node_from2],name_to_node.count as u64);
                //print(ws[name_node_from1],",",ws[name_node_from2],",",ws[name_node_to]);
                instrus.push(Instru.Between{node_from1,node_from2,node_to});
                degrees.push_n(0,name_to_node.count-degrees.len);
                degrees[node_from1]++;
                degrees[node_from2]++;
                degrees[node_to]++;
            },
            _=>{ // from
                const d_coord=2;
                const name_node_from=4;
                let split_d_coord = split(ws[d_coord],',');
                let dx = parse_int(split_d_coord[0]);
                let dy = parse_int(split_d_coord[1]);
                let node_from = name_to_node.get_or_insert(ws[name_node_from],name_to_node.count as u64);
                //print(ws[name_node_from],",",ws[name_node_to]);
                degrees.push_n(0,name_to_node.count-degrees.len);
                degrees[node_from]++;
                degrees[node_to]++;
                instrus.push(Instru.From{dx, dy, node_from, node_to});
            },
        }
    }
    node_coords.push_n(Option<i64[2]>.None, name_to_node.count - node_coords.len);
    degrees.push_n(0,name_to_node.count-degrees.len+1);
    var sum:u64=0;
    let offsets = degrees.map() {let ret = sum; sum+=it; ret};
    let its: u64[>..] = [];
    its.push_n(0,name_to_node.count);
    let compact_edges : Instru..?[>..] = [];
    let nul_ref: Instru..? = null;
    compact_edges.push_n(nul_ref,offsets[name_to_node.count] as i64);
    for instr,i in instrus{
        match instr{
            From &f =>{
                let edge_from = its[f.node_from] + offsets[f.node_from];
                compact_edges[edge_from] .= instr;
                its[f.node_from]++;
                let edge_to = its[f.node_to] + offsets[f.node_to];
                compact_edges[edge_to]  .= instr;
                its[f.node_to]++;
            },
            Between &b=>{
                let edge_from1 = its[b.node_from1] + offsets[b.node_from1];
                compact_edges[edge_from1] .= instr;
                its[b.node_from1]++;
                let edge_from2 = its[b.node_from2] + offsets[b.node_from2];
                compact_edges[edge_from2] .= instr;
                its[b.node_from2]++;
                let edge_to = its[b.node_to] + offsets[b.node_to];
                compact_edges[edge_to] .= instr;
                its[b.node_to]++;
            }
        }
    }
     

    let goal = name_to_node.get("X");
    guard goal else {print("no goal"); exit(1)};


    recursive fn dfs_instr(instr:Instru..&)->bool{
        let nul_u64: u64? = null;
        const to_process_node : u64? = match instr{
            From &f=>{
                var ret: u64? =if_only_first(node_coords[f.node_from],node_coords[f.node_to],nul_u64){ coord_from =>
                    node_coords[f.node_to] = Option<i64[2]>.Some{value: [coord_from.value[0]+f.dx,coord_from.value[1]+f.dy]};
                    let ret: u64? = f.node_to;
                    ret
                };
                guard ret==null else { ret };
                ret .= if_only_first(node_coords[f.node_to],node_coords[f.node_from],nul_u64){ coord_to =>
                    node_coords[f.node_from] = Option<i64[2]>.Some{value: [coord_to.value[0]-f.dx,coord_to.value[1]-f.dy]};
                    let ret: u64? = f.node_from;
                    ret
                };
                ret
            },
            Between &b=>{
                var ret: u64? = if_only_two_first(node_coords[b.node_from1],node_coords[b.node_from2],node_coords[b.node_to],nul_u64){ coord_from1,coord_from2 =>
                    let x = (coord_from1.value[0]+coord_from2.value[0])/2;
                    let y = (coord_from1.value[1]+coord_from2.value[1])/2;
                    node_coords[b.node_to] = Option<i64[2]>.Some{value: [x,y]};
                    let ret: u64? = b.node_to;
                    ret
                };
                guard ret==null else { ret };
                ret .= if_only_two_first(node_coords[b.node_from1],node_coords[b.node_to],node_coords[b.node_from2],nul_u64){ coord_from1,coord_to =>
                    let x = 2*coord_to.value[0]-coord_from1.value[0];
                    let y = 2*coord_to.value[1]-coord_from1.value[1];
                    node_coords[b.node_from2] = Option<i64[2]>.Some{value: [x,y]};
                    let ret: u64? = b.node_from2;
                    ret
                };
                guard ret==null else { ret };
                ret .= if_only_two_first(node_coords[b.node_from2],node_coords[b.node_to],node_coords[b.node_from1],nul_u64){ coord_from2,coord_to =>
                    let x = 2*coord_to.value[0]-coord_from2.value[0];
                    let y = 2*coord_to.value[1]-coord_from2.value[1];
                    node_coords[b.node_from1] = Option<i64[2]>.Some{value: [x,y]};
                    let ret: u64? = b.node_from1;
                    ret
                };
                ret
            }
        };
        guard to_process_node else { false};
        if to_process_node==goal{
            return true;
        }
        for other_instr in compact_edges[offsets[to_process_node]..offsets[to_process_node+1]]{
            guard other_instr else { print("Invalid instruction");continue;};
            guard !dfs_instr(other_instr) else { return true;};
        }
        false
    }

    /*for instr in instrus{
        if dfs_instr(instr){
            break;
        }
    }*/


    //implemented by ChatGPT
    solve_wiedemann(instrus, node_coords, goal);

}

struct SparseEquation {
    nodes: i64[3],
    coeffs: u32[3],
    count: i64,
    rhs: u32[2]
}

fn wd_dot(a: const u32[:], b: const u32[:]) -> u32 {
    var result: u32 = 0;

    for i in a.len {
        result = mod_add(result, mod_mul(a[i], b[i]));
    }

    result
}

fn wd_copy(src: const u32[:], dst: u32[:]) {
    for i in src.len {
        dst[i] = src[i];
    }
}

// Xorshift32 : suffisant pour notre solveur probabiliste.
fn wd_random(state: u32&) -> u32 {
    state = state ^ (state << 13);
    state = state ^ (state >> 17);
    state = state ^ (state << 5);

    let r: u32 = state % 2147483647;

    if r == 0 { 1 } else { r }
}

fn berlekamp_massey(
    s: const u32[:],
    c: u32[:]
) -> i64 {
    let capacity = s.len + 1;

    let b: u32[>..] = [];
    let t: u32[>..] = [];

    b.push_n(0, capacity);
    t.push_n(0, capacity);

    for i in c.len {
        c[i] = 0;
    }

    c[0] = 1;
    b[0] = 1;

    var l: i64 = 0;
    var shift: i64 = 1;
    var last_delta: u32 = 1;

    for i in s.len {
        // Erreur de prédiction.
        var delta = s[i];

        for j in l {
            delta = mod_add(
                delta,
                mod_mul(c[j+1], s[i-j-1])
            );
        }

        if delta == 0 {
            shift++;
            continue;
        }

        wd_copy(c, t);

        let factor = mod_mul(
            delta,
            mod_inv(last_delta)
        );

        // Correction du polynôme.
        for j in (capacity - shift) {
            if b[j] == 0 {
                continue;
            }

            c[j+shift] = mod_sub(
                c[j+shift],
                mod_mul(factor, b[j])
            );
        }

        if 2*l <= i {
            l = i + 1 - l;
            wd_copy(t, b);
            last_delta = delta;
            shift = 1;
        } else {
            shift++;
        }
    }

    l
}

fn solve_wiedemann(instrus, node_coords, goal: u64) {
    if node_coords[goal] != Option<i64[2]>.None {
        print(node_coords[goal]);
        return;
    }

    // ============================================
    // 1. Réindexation des inconnues
    // ============================================

    let node_to_col: i64[>..] = [];
    node_to_col.push_n(-1, node_coords.len);

    var n: i64 = 0;

    for coord, i in node_coords {
        if coord == Option<i64[2]>.None {
            node_to_col[i] = n;
            n++;
        }
    }

    let goal_col = node_to_col[goal];

    // ============================================
    // 2. Construction du système sparse
    // ============================================

    let equations: SparseEquation[>..] = [];

    fn add_term(
        eq: SparseEquation&,
        node: u64,
        coeff: u32
    ) {
        match node_coords[node] {
            Some coord => {
                // Déplacer les valeurs connues vers RHS.
                for k in 2 {
                    eq.rhs[k] = mod_sub(
                        eq.rhs[k],
                        mod_mul(
                            coeff,
                            mod_from_signed(coord.value[k])
                        )
                    );
                }
            },
            None => {
                let col = node_to_col[node];

                // Fusionner les coefficients si un node
                // apparaît plusieurs fois.
                for j in eq.count {
                    if eq.nodes[j] == col {
                        eq.coeffs[j] = mod_add(
                            eq.coeffs[j], coeff
                        );
                        return;
                    }
                }

                eq.nodes[eq.count] = col;
                eq.coeffs[eq.count] = coeff;
                eq.count++;
            }
        }
    }

    let minus_one = mod_from_signed(-1);
    let minus_two = mod_from_signed(-2);

    for instr in instrus {
        var eq = SparseEquation {
            nodes: [0,0,0],
            coeffs: [0,0,0],
            count: 0,
            rhs: [0,0]
        };

        match instr {
            From &f => {
                eq.rhs[0] = mod_from_signed(f.dx);
                eq.rhs[1] = mod_from_signed(f.dy);

                add_term(eq, f.node_from, minus_one);
                add_term(eq, f.node_to, 1);
            },
            Between &b => {
                add_term(eq, b.node_from1, 1);
                add_term(eq, b.node_from2, 1);
                add_term(eq, b.node_to, minus_two);
            }
        }

        var nonzero = false;

        for j in eq.count {
            if eq.coeffs[j] != 0 {
                nonzero = true;
            }
        }

        if nonzero {
            equations.push(eq);
        } else {
            if eq.rhs[0] != 0 || eq.rhs[1] != 0 {
                print("Inconsistent equation!");
                return;
            }
        }
    }

    let m = equations.len;

    print("Unknown nodes: ", n);
    print("Remaining equations: ", m);

    if m == 0 {
        print("No remaining equations.");
        return;
    }

    // ============================================
    // 3. Allocation des buffers
    // ============================================

    let diagonal: u32[>..] = [];
    let row_scale: u32[>..] = [];

    let tmp: u32[>..] = [];
    let scaled: u32[>..] = [];

    let rhs: u32[>..] = [];
    let projection: u32[>..] = [];

    let v: u32[>..] = [];
    let next: u32[>..] = [];

    let sequence: u32[>..] = [];
    let polynomial: u32[>..] = [];

    diagonal.push_n(0, n);
    row_scale.push_n(1, m);

    tmp.push_n(0, n);
    scaled.push_n(0, m);

    rhs.push_n(0, m);
    projection.push_n(0, m);

    v.push_n(0, m);
    next.push_n(0, m);

    sequence.push_n(0, 2*m);
    polynomial.push_n(0, 2*m+1);

    // ============================================
    // 4. Opérateurs matriciels implicites
    // ============================================

    fn apply_a(input: const u32[:], output: u32[:]) {
        for eq, i in equations {
            var value: u32 = 0;

            for j in eq.count {
                value = mod_add(
                    value,
                    mod_mul(
                        eq.coeffs[j],
                        input[eq.nodes[j]]
                    )
                );
            }

            output[i] = value;
        }
    }

    fn apply_at(input: const u32[:], output: u32[:]) {
        for i in output.len {
            output[i] = 0;
        }

        for eq, i in equations {
            for j in eq.count {
                let node = eq.nodes[j];

                output[node] = mod_add(
                    output[node],
                    mod_mul(eq.coeffs[j], input[i])
                );
            }
        }
    }

    fn apply_m(input: const u32[:], output: u32[:]) {
        // E = identité au premier essai.
        for i in m {
            scaled[i] = mod_mul(
                input[i], row_scale[i]
            );
        }

        // A^T * E * input
        apply_at(scaled, tmp);

        // D * A^T * E * input
        for i in n {
            tmp[i] = mod_mul(tmp[i], diagonal[i]);
        }

        // A * D * A^T * E * input
        apply_a(tmp, output);
    }

    // ============================================
    // 5. Wiedemann
    // ============================================

    var seed: u32 = 123456789;

    for attempt in 8 {
        print("Wiedemann attempt: ", attempt+1);

        // Préconditionnement aléatoire.
        for i in n {
            diagonal[i] = wd_random(seed);
        }

        for i in m {
            projection[i] = wd_random(seed);

            // Préconditionnement supplémentaire
            // en cas d'échec du premier essai.
            row_scale[i] = if attempt == 0 {
                1
            } else {
                wd_random(seed)
            };
        }

        // RHS = A * D * e_X
        for i in n {
            tmp[i] = 0;
        }

        tmp[goal_col] = diagonal[goal_col];

        apply_a(tmp, rhs);

        // ----------------------------------------
        // Séquence de Krylov
        // ----------------------------------------

        wd_copy(rhs, v);

        for i in sequence.len {
            sequence[i] = wd_dot(projection, v);

            apply_m(v, next);
            wd_copy(next, v);
        }

        // ----------------------------------------
        // Polynôme minimal
        // ----------------------------------------

        let l = berlekamp_massey(
            sequence,
            polynomial
        );

        print("Minimal polynomial degree: ", l);

        if l == 0 || polynomial[l] == 0 {
            print("Invalid minimal polynomial.");
            continue;
        }

        // ----------------------------------------
        // Reconstruction par Horner
        // ----------------------------------------

        wd_copy(rhs, v);

        for i in 1..l {
            apply_m(v, next);

            for j in m {
                v[j] = mod_add(
                    next[j],
                    mod_mul(polynomial[i], rhs[j])
                );
            }
        }

        let factor = mod_sub(
            0,
            mod_inv(polynomial[l])
        );

        for i in m {
            v[i] = mod_mul(v[i], factor);
        }

        // ----------------------------------------
        // Validation M*v = RHS
        // ----------------------------------------

        apply_m(v, next);

        var valid = true;

        for i in m {
            if next[i] != rhs[i] {
                valid = false;
                break;
            }
        }

        if !valid {
            print("Wiedemann validation failed.");
            continue;
        }

        // w = E*v
        for i in m {
            v[i] = mod_mul(v[i], row_scale[i]);
        }

        // ========================================
        // 6. Validation du certificat dual
        // ========================================

        apply_at(v, tmp);

        valid = true;

        for i in n {
            let expected: u32 = if i == goal_col {
                1
            } else {
                0
            };

            if tmp[i] != expected {
                valid = false;
                break;
            }
        }

        if !valid {
            print("A^T*w != e_X");
            continue;
        }

        // ========================================
        // 7. Extraction des coordonnées de X
        // ========================================

        var x: u32 = 0;
        var y: u32 = 0;

        for eq, i in equations {
            x = mod_add(
                x,
                mod_mul(v[i], eq.rhs[0])
            );

            y = mod_add(
                y,
                mod_mul(v[i], eq.rhs[1])
            );
        }

        print("Dual certificate validated!");
        print("X: ",
            mod_to_signed(x), ", ",
            mod_to_signed(y)
        );

        return;
    }

    print("Failed to determine X after 8 attempts.");
}


fn if_only_first<A,R,F>(a: Option<A>, b: Option<A>, fallback: R?) -> R?{
    match a{
        Some a => {
            if b==Option<A>.None{
                F(a)
            }else{
                fallback
            }
        },
        None => {fallback}
    }
}

fn if_only_two_first<A,R,F>(a: Option<A>, b: Option<A>, c: Option<A>, fallback: R?) -> R?{
    match a{
        Some a => {
            match b{
                Some b => {
                    if c==Option<A>.None{
                        F(a,b)
                    }else{
                        fallback
                    }
                },
                None => {fallback}
            }
        },
        None => {fallback}
    }
}

const MOD_P: u32 = 2147483647;

// Conversion d'un entier signé vers un résidu.
fn mod_from_signed(a: i64) -> u32 {
    (a % (MOD_P as i64)) as u32
}

// Conversion vers une représentation signée centrée.
fn mod_to_signed(a: u32) -> i64 {
    if a > MOD_P / 2 {
        return (a as i64) - (MOD_P as i64);
    }

    a
}

// Addition modulaire.
fn mod_add(a: u32, b: u32) -> u32 {
    let s = a + b;

    if s >= MOD_P {
        return s - MOD_P;
    }

    s
}

// Soustraction modulaire.
fn mod_sub(a: u32, b: u32) -> u32 {
    if a >= b {
        return a - b;
    }

    MOD_P - (b - a)
}

// Multiplication avec réduction de Mersenne.
fn mod_mul(a: u32, b: u32) -> u32 {
    let x = (a as u64) * (b as u64);
    let p = MOD_P as u64;

    let r = (x & p) + (x >> 31);

    if r >= p {
        return (r - p) as u32;
    }

    r as u32
}

// Exponentiation binaire.
fn mod_pow(a: u32, exp: u32) -> u32 {
    var base = a;
    var e = exp;
    var result: u32 = 1;

    while e != 0 {
        if (e & 1) != 0 {
            result = mod_mul(result, base);
        }

        base = mod_mul(base, base);
        e = e >> 1;
    }

    result
}

// Inverse modulaire : petit théorème de Fermat.
fn mod_inv(a: u32) -> u32 {
    assert(a != 0);
    mod_pow(a, MOD_P - 2)
}