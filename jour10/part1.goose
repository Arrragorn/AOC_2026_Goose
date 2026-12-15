import std;
import dictionary;
import os;

fn main() {
	let filename = "jour10/input_test1.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1); }
	var res =1;
	each_split(out,"\n\n"){ blk=>
        let lines = split(trim(blk),'\n');
        for  &l in lines{
            l = trim(l);
        }
        const m = lines.len;
        const n= lines[0].len;
        let robots_pos: i64[2][>..]  = [];
        for l in lines{
            for c in l{

            }
        }
        
    }
}