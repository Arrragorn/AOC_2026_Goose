import std;
import os;

fn main(){
    let filename = "jour2/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    var res=0;
    for c in out{
        let diff = (color_to_pos(c)-res)%6;
        res += if diff==0 { 6 } else { diff };
    }
    print(res)
}

fn color_to_pos(c){
    match c{
        'r' => 0,
        'o' => 1,
        'y' => 2,
        'g' => 3,
        'b' => 4,
        _   => 5,
    }
}