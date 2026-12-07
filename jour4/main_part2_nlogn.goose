import std;
import os;

fn main(){
    const MOD: u32 = (1<<(1<<4))+1; // F4
    let filename = "jour4/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    var res  =0;
    let b0: u32[>..] = [];
    let b1: u32[>..] = [];
    let b2: u32[>..] = [];
    let b3: u32[>..] = [];
    let w: u32[>..] = [];
    var mult: u32 = 1;
    for c in out{
        if ascii::is_alpha(c) || c=='?'{
            let pos=color_to_pos(c);
            b0.push(pos&1);
            b1.push((pos>>1)&1);
            b2.push((pos>>2)&1);
            b3.push((pos>>3)&1);
            w.push(mult);
            mult*=3;
            mult%=MOD;
        }
    }
    for
    




}

fn color_to_pos(c:u8)->u8{
    match c{
        'r' => 0x3,
        'o' => 0x5,
        'y' => 0x6,
        'g' => 0xc,
        'b' => 0xa,
        'v' => 0x9,
         _ => 0,
    }
}