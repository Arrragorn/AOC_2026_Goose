import std;
import os;
import dictionary;

enum Instru { From { dx: i64, dy: i64, node_from: u64, node_to: u64 }, Between { node_from1: u64, node_from2: u64 , node_to: u64},BetweenInv { node_from1: u64, node_from2: u64 , node_to: u64}}

fn main(){
    let filename = "jour7/input_test1.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    var name_to_node = dictionary<const u8[:], u64> {};
    var instrus : Instru[>..] = [];
    var i: u64=0;
    each_split(out,'\n'){ l=>
        let ws = words(trim(l));
        const name_node_to = 0;
        const choose_word = 2;
        let node_to = name_to_node.get_or_insert(ws[name_node_to],name_to_node.count as u64);
        match ws[choose_word][0]{
            'a'=> { //at
                const coord=3;
            },
            'b'=> { //between
                const name_node_from1 = 3;
                const name_node_from2 = 5;
                let node_from1 = name_to_node.get_or_insert(ws[name_node_from1],name_to_node.count as u64);
                let node_from2 = name_to_node.get_or_insert(ws[name_node_from2],name_to_node.count as u64);
                instrus.push(Instru.Between{   node_from1,         node_from2,            node_to});
                instrus.push(Instru.BetweenInv{node_from1:node_to, node_from2:node_from2, node_to:node_from1});
                instrus.push(Instru.BetweenInv{node_from1:node_to, node_from2:node_from1, node_to:node_from2});
            },
            _=>{ // from
                const d_coord=2;
                const name_node_from=4;
                let split_d_coord = split(ws[d_coord],',');
                let dx = parse_int(split_d_coord[0]);
                let dy = parse_int(split_d_coord[1]);
                let node_from = name_to_node.get_or_insert(ws[name_node_from],name_to_node.count as u64);
                instrus.push(Instru.From{dx,     dy,     node_from,         node_to});
                instrus.push(Instru.From{dx:-dy, dy:-dx, node_from:node_to, node_to:node_from});


            },
        }
    }
}




