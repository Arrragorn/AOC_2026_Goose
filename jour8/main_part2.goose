import os;


fn main(){
    let filename = "jour8/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    let lines = split(out,'\n');
    let seed = words(trim(lines[0]))[1];
    let start = parse_int( words(trim(lines[1]))[2]) + 100000000000000;
    let length = parse_int( words(trim(lines[2]))[2]);
    print("seed ",seed);
    print("start ", start);
    print("length ", length);

    let res: u8[>..] = [];
    for i in 0..length{
        var i = i+start-1;
        //print("**********");
        while i>=seed.len{
            //print("char ",i);
            let step = (isqrt(1+8*(i-seed.len))+1)/2;
            //print("step ",step);
            let read_pos = step-1;
            let pivot = (step*(step-1))/2+seed.len;
            //print("pivot ",pivot);
            i = step-1-(i-pivot)+read_pos;
            //print("new i ",i);
           
        }
        res.push(seed[i]);
    }
    print(res);

}
