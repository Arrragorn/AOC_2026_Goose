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
        var blk_res =0;
        let visited : bool[>..] = [];
        visited.push_n(false,n*m);
        for l,i in lines{
            for c,j in l{
                if c=='@'{
                    let a: i64[2][>..] = [];
                    let b: i64[2][>..] = [];
                    var incomming = a;
                    var outgoing = b;
                    incomming.push([i,j]);
                    var found = false;
                    while incomming.len>0{
                        for ij in incomming{
                            const i = ij[0];
                            const j = ij[1];
                            found = lines[i][j]=='S';
                            guard !found;
                                                        
                        }
                        guard !found;
                        incomming.clear();
                        let tmp = incomming;
                        incomming .= outgoing;
                        outgoing .= tmp;
                        blk_res ++;
                    }
                }
            }
        }   

    }
}