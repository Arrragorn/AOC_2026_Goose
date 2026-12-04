import std;
import os;

fn main(){
    let start = clock_ns();
    let filename = "jour3/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    let rows = split(out,'\n');
    const m = rows.len;
    const n = rows[0].len;
    var res=0;
    for size in 1..m.min(n){
        for rot in 0..size{
            for i in 0..(m-size){
                for j in 0..(n-size){
                    if rows[i+rot][j]=='#' &&
                    rows[i+size][j+rot]=='#' &&
                    rows[i][j+size-rot]=='#' &&
                    rows[i+size-rot][j+size]=='#'{
                        res++;
                    }
                }
            }
        }
    }
    let elapsed = clock_ns() - start;

    print(res);
    print("Elapsed time: ", elapsed, " ns");
}