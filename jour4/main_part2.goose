import std;
import os;

fn main(){
    let filename = "jour4/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    for period in 1..out.len{
        var w: u8[>..]=[];
        var kount=0;
        var ok = true;
        for k in out{
            if ascii::is_alpha(k) == false && k != '?'{
                continue;
            }
            if kount<period{
                w.push(color_to_pos(k));
            }else{
                if w[kount%period]&color_to_pos(k)==0{
                    ok = false;
                    break;
                }
                w[kount%period] &= color_to_pos(k);
            }
            kount++;
        }
        if ok {
            print(period);
            return;
        }
    }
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