import std;
import os;
import dictionary;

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
     

    let goal = name_to_node.get("SHOVEL");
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

    for instr in instrus{
        if dfs_instr(instr){
            break;
        }
    }

    print(node_coords[goal]);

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