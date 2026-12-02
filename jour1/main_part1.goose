import std;
import dictionary;
import os;

fn main() {
	let filename = "jour1/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1); }
	var max0: u64 = 0;
	var max1: u64 = 0;
	var max2: u64 = 0;
	let freqs: u64[1000] = [0; 1000];
	each_word(out){ w=>
		let num,ok = parse_uint(w);
		freqs[num]++;
		if num!=max0 && num!=max1 && num!= max2{
			if freqs[num]>freqs[max0]{
				max2=max1;
				max1=max0;
				max0=num;
			}else if freqs[num]>freqs[max1]{
				max2 = max1;
				max1 = num;
			}else if freqs[num]>freqs[max2]{
				max2 = num;
			}

		}else{
			cswap(max1,max2,freqs);
			cswap(max0,max1,freqs);
			//cswap(max0,max2,freqs);
		}
	}
	print(max0*max1*max2);
}

fn cswap(a : u64&,b : u64&,freqs){
	if freqs[a]<freqs[b]{swap(a,b)}
}