import std;
import os;

fn main(){
    let filename = "jour4/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    var res  =0;
    for c in out{
        if ascii::is_alpha(c) || c=='?'{
            res++;
        }
    }
    print(res)
}

fn color_to_pos(c:u8)->u8{
    match c{
        'r' => 1,
        'o' => 2,
        'y' => 4,
        'g' => 8,
        'b' => 16,
        'v' => 32,
         _ => 64-1,
    }
}