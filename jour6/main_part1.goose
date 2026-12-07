import std;
import os;


fn main(){
    let filename = "jour6/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    let ids_to_node = [-1;2027];
    let nodes_to_id: i64[>..] = [];
    let degree : i64[>..] = [];
    let edges: i64[2][>..]=[];
    each_word(out){ w=>
        let split_w = split(w,'-');
        let a = parse_int(split_w[0]);
        if ids_to_node[a]==-1{
            ids_to_node[a] = nodes_to_id.len;
            nodes_to_id.push(a);
            degree.push(0);
        }
        each_split(split_w[1],','){ num=>
            let b = parse_int(num);
            if ids_to_node[b]==-1{
                ids_to_node[b] = nodes_to_id.len;
                nodes_to_id.push(b);
                degree.push(0);
            }
            degree[ids_to_node[a]]++;
            degree[ids_to_node[b]]++;
            edges.push([ids_to_node[a],ids_to_node[b]]);
        }
    }
    var sum = 0;
    degree.push(0);
    let offsets = degree.map() {let ret = sum; sum+=it; ret};
    let compact_edges : i64[>..] = [];
    compact_edges.push_n(0,offsets[nodes_to_id.len]);
    let its: i64[>..] = [];
    its.push_n(0,nodes_to_id.len);
    for e in edges{
        let a = e[0];
        let b = e[1];
        compact_edges[offsets[a]+its[a]] = b;
        compact_edges[offsets[b]+its[b]] = a;
        its[a]++;
        its[b]++;
    }
    for node in 0..nodes_to_id.len{
        sort(compact_edges[offsets[node]..offsets[node+1]]);
    }
    
    var first_corner: i64=-1;
    for d,i in degree{
        if d==2{
            first_corner = i;
            break;
        }
    }
    guard first_corner!=-1 else { print("pas de coin, le casse tête est impossible "); exit(1);}
    let n = isqrt(nodes_to_id.len);
    print(nodes_to_id[dfs1(first_corner,-1,-1,n/2,offsets,compact_edges)])
}

recursive fn dfs1(node:i64,prev1:i64,prev2:i64,countdown:i64,offsets: i64[:],compact_edges: i64[:])->i64{
    if countdown==0{
        node
    }else{
        var a = -1;
        var b = -1;
        for other in compact_edges[offsets[node]..offsets[node+1]]{
            if other!=prev1 && other!=prev2{
                if a==-1{
                    a=other;
                }else{
                    b=other;
                    break;
                }
            }
        }
        dfs2(a,b,node,countdown-1,offsets,compact_edges)
    }
}

recursive fn dfs2(node1:i64,node2:i64,prev:i64,countdown:i64,offsets: i64[:],compact_edges: i64[:])->i64{
    var it1 = offsets[node1];
    var it2 = offsets[node2];
    while it1<offsets[node1+1] && it2<offsets[node2+1]{
        let other1 = compact_edges[it1];
        let other2 = compact_edges[it2];
        if other1==other2{
            if prev != other1{
                return dfs1(other1,node1,node2,countdown,offsets,compact_edges);
            }
            it1++;
            it2++;
        }else if other1<other2{
            it1++;
        }else{
            it2++;
        }
    }

    print("boum");
    0
}




