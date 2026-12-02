import std;
import os;

fn main(){
    let filename = "jour2/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    /*var freq = [0;6];
    for c in out{
        freq[color_to_pos(c)]++;
    }
    var res = 6*(freq[0] + freq[1] + freq[2] + freq[3] + freq[4] + freq[5])-5; 
    */
    print(6*out.len-5); //works only if there is at least one orange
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