import std;
import dictionary;
import os;

fn main() {
	let filename = "jour1/input.txt";
	var out: u8[>..] = [];
	var compact_nums: u64[>..]=[];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1); }
	var min0: u64 = 0;
	var min1: u64 = 0;
	var min2: u64 = 0;
	let freqs: u64[1000] = [0; 1000];
	freqs[0]=10000000;
	for w in words(out){
		let num,ok = parse_uint(w);
		if freqs[num]==0{
			compact_nums.push(num);
		}
		freqs[num]++;
	}
	for num in compact_nums{
		if freqs[num]<freqs[min0]{
			min2=min1;
			min1=min0;
			min0=num;
		}else if freqs[num]<freqs[min1]{
			min2 = min1;
			min1 = num;
		}else if freqs[num]<freqs[min2]{
			min2 = num;
		}
	}
	print(min0*min1*min2);
}
