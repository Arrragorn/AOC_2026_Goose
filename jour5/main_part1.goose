import std;
import os;

enum Button { Append { a: u64 }, Mult { a: u64}, Div {a: u64}, Replace{a: u64, b:u64}, Oct, Bkps }

fn apply(button:Button.Append,val:u64)->u64{
    val*10+button.a
}
fn apply(button:Button.Mult,val:u64)->u64{
    val*button.a
}
fn apply(button:Button.Div,val:u64)->u64{
    val/button.a
}
fn apply(button:Button.Replace,val:u64)->u64{
    if val==0 && button.a==0{
        button.b
    }else{
        var val = val;
        var res: u64= 0;
        var mult:u64=1;
        while val>0{
            var rem = val%10;
            if rem== button.a{
                rem=button.b;
            }
            res+= mult*rem;
            val/=10;
            mult*=10;
        }
        res
    }
    
}
fn apply(button:Button.Oct,val:u64)->u64{
    var val = val;
    var res: u64= 0;
    var mult:u64=1;
    while val>0{
        res+=mult*(val%8);
        val/=8;
        mult*=10;
    }
    res
}
fn apply(button:Button.Bkps,val:u64)->u64{
    val/10
}
fn main(){
    let filename = "jour5/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    var buttons: Button..[>..] = [];
    each_word(out){ w=>
        let w = w[1..(w.len-1)]; // remove brackets []
        let button: Button = match w[0]{
            'o' => Button.Oct,
            'b' => Button.Bkps,
            '*' => {
                let a,_ = parse_uint(w[1..]);
                Button.Mult {a}},
            '/' => {
                let a,_ = parse_uint(w[1..]);
                Button.Div {a}},
            _ => {
                let a,ok = parse_uint(w);
                if ok{
                    Button.Append {a}
                }else{
                    let replace_params = split(w,"->");
                    guard replace_params.len==2 else {print("ben cul"); exit(1)};
                    let a,_ = parse_uint(replace_params[0]);
                    let b,_ = parse_uint(replace_params[1]);
                    Button.Replace {a,b}
                }
            },
        };
        buttons.push(button);
    }
    let seen = [false;1000];
    seen[0]=true;
    var res: u64 = 0;
    let a :u64[>..<] = [0];
    let b :u64[>..<] = [];
    var incoming = a;
    var outgoing = b;
    for _ in 0..3{
        for val in incoming{
            res+= val;
            for button in buttons{
                let new_val = apply(button,val);
                if !seen[new_val]{
                    seen[new_val]=true;
                    outgoing.push(new_val);
                }
            }
        }
        incoming.clear();
        let tmp = incoming;
        incoming .= outgoing;
        outgoing .= tmp;

    }
    for val in incoming{
        res+=val;
    }
    print(res);
}
