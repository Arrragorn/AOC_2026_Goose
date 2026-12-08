import std;
import os;
import dictionary;

enum Instru { From { dx: i64, dy: i64, node: u64 }, Between { node1: u64, node2: u64 }}


fn main(){
    let filename = "jour7/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    let ids_to_node = [-1;2027];
    let nodes_to_id: i64[>..] = [];
    let degree : i64[>..] = [];
    let edges: i64[2][>..]=[];
    each_word(out){ l=>
        print(l);
    }
}




