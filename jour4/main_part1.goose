import std;
import os;

fn main(){
    let filename = "jour4/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    var res=0;
    each_word(out){ w=>
        var w_ref: u8[8] = [0;8];
        for i in 0..w.len{
            w_ref[i] = color_to_pos(w[i]);
        }
        for i in w.len..8{
            w_ref[i] = color_to_pos('?');
        }

        const w_ref = w_ref;
        var val = 8;
        for period in 1..8{
            var w1 = copy(w_ref);
            var ok = true;
            for i in period..8{
                ok = ok && (w1[i%period]&w_ref[i]!=0);
                w1[i%period] &= w_ref[i];
            }
            if ok {
                val = period;
                break;
            }
        }
        res+=val;
    }
    print(res);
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