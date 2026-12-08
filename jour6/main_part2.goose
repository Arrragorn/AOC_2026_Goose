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
    
    let dist_2026: i64[>..] = [];
    dist_2026.push_n(0,nodes_to_id.len);
    let node2026  = ids_to_node[2026];
    for it1 in offsets[node2026]..offsets[node2026+1]{
        for it2 in (it1+1)..offsets[node2026+1]{
            dfs2(compact_edges[it1],compact_edges[it2],node2026,dist_2026,offsets,compact_edges);
        }
    }
 
    var r1_sqr = -1;
    let node1  = ids_to_node[1];
    if dist_2026[node1] >0{
        let a = dist_2026[node1];
        let b = a%2;
        r1_sqr = (a*a+b*b)/2;
    }else{
        for it1 in offsets[node1]..offsets[node1+1]{
            for it2 in (it1+1)..offsets[node1+1]{
                r1_sqr = dfs_dist2(compact_edges[it1],compact_edges[it2],node1,1,dist_2026,offsets,compact_edges);
                if r1_sqr>0{break;}
            }
            if r1_sqr>0{break;}
        }
    }
    
    var r2_sqr = -1;
    let node2  = ids_to_node[2];
    if dist_2026[node2] >0{
        let a = dist_2026[node2];
        let b = a%2;
        r2_sqr = (a*a+b*b)/2;
    }else{
        for it1 in offsets[node2]..offsets[node2+1]{
            for it2 in (it1+1)..offsets[node2+1]{
                r2_sqr = dfs_dist2(compact_edges[it1],compact_edges[it2],node2,1,dist_2026,offsets,compact_edges);
                if r2_sqr>0{break;}
            }
            if r2_sqr>0{break;}
        }
    }

    var r3_sqr = -1;
    let node3  = ids_to_node[3];
    if dist_2026[node3] >0{
        let a = dist_2026[node3];
        let b = a%2;
        r3_sqr = (a*a+b*b)/2;
    }else{
        for it1 in offsets[node3]..offsets[node3+1]{
            for it2 in (it1+1)..offsets[node3+1]{
                r3_sqr = dfs_dist2(compact_edges[it1],compact_edges[it2],node3,1,dist_2026,offsets,compact_edges);
                if r3_sqr>0{break;}
            }
            if r3_sqr>0{break;}
        }
    }

/*
    The light with ID 1 goes at coordinates 47,30.
    The light with ID 2 goes at coordinates 29,59.
    The light with ID 3 goes at coordinates 56,35.
*/
    print(r1_sqr,", ",r2_sqr,", ",r3_sqr);
    guard r1_sqr>0 && r2_sqr>0 && r3_sqr>0;

    let x1=47;
    let x2=29;
    let x3=56;
    let y1=30;
    let y2=59;
    let y3=35;

    let A = 2*(x2-x1);
    let B = 2*(y2-y1);
    let C = r1_sqr-r2_sqr-x1*x1+x2*x2-y1*y1+y2*y2;
    let D = 2*(x3-x2);
    let E = 2*(y3-y2);
    let F= r2_sqr-r3_sqr-x2*x2+x3*x3-y2*y2+y3*y3;

    let x = (C*E-F*B)/(A*E-B*D);
    let y  =(A*F-D*C)/(A*E-B*D);

    print(x,",",y);

}

recursive fn dfs1(node:i64,prev1:i64,prev2:i64,dist_2026 : i64[:],offsets: i64[:],compact_edges: i64[:]){
    dist_2026[node] = dist_2026[prev1]+1;
    if offsets[node+1]-offsets[node]==4{ //if edge not reached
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
        dfs2(a,b,node,dist_2026,offsets,compact_edges);
    }else{
        for other in compact_edges[offsets[node]..offsets[node+1]]{
            if other != prev1 && other != prev2 {
                dist_2026[other] = dist_2026[node] + 1;
            }
        }
    }
}

recursive fn dfs2(node1:i64,node2:i64,prev:i64,dist_2026 : i64[:],offsets: i64[:],compact_edges: i64[:]){
    dist_2026[node1] = dist_2026[prev]+1;
    dist_2026[node2] = dist_2026[prev]+1;
    var it1 = offsets[node1];
    var it2 = offsets[node2];
    while it1<offsets[node1+1] && it2<offsets[node2+1]{
        let other1 = compact_edges[it1];
        let other2 = compact_edges[it2];
        if other1==other2{
            if prev != other1{
                dfs1(other1,node1,node2,dist_2026,offsets,compact_edges);
                return;
            }
            it1++;
            it2++;
        }else if other1<other2{
            it1++;
        }else{
            it2++;
        }
    }
}




recursive fn dfs_dist1(node:i64,prev1:i64,prev2:i64,dist: i64,dist_2026 : i64[:],offsets: i64[:],compact_edges: i64[:])->i64{
    if dist_2026[node] >0{
        let a = dist_2026[node];
        let b = dist + a%2;
        return (a*a+b*b)/2
    }else if offsets[node+1]-offsets[node]==4{ //if edge not reached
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
        return dfs_dist2(a,b,node,dist+1,dist_2026,offsets,compact_edges);
    }
    -1
}

recursive fn dfs_dist2(node1:i64,node2:i64,prev:i64,dist: i64,dist_2026 : i64[:],offsets: i64[:],compact_edges: i64[:])->i64{
    var it1 = offsets[node1];
    var it2 = offsets[node2];
    while it1<offsets[node1+1] && it2<offsets[node2+1]{
        let other1 = compact_edges[it1];
        let other2 = compact_edges[it2];
        if other1==other2{
            if prev != other1{
                return dfs_dist1(other1,node1,node2,dist+1,dist_2026,offsets,compact_edges);
                
            }
            it1++;
            it2++;
        }else if other1<other2{
            it1++;
        }else{
            it2++;
        }
    }
    -1
}