import std;
import dictionary;
import os;

fn main() {
	let filename = "jour10/input.txt";
	var out: u8[>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1); }
	print("File size:", out.len);
	var res =1;
	each_split(out,"\r\n\r\n"){ blk=>
        //print("Block size:", blk.len);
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
                    visited[i*n+j] = true;
                    
                    while incomming.len>0{
                        for ij in incomming{
                            const i = ij[0];
                            const j = ij[1];
                            if lines[i][j]=='S'{
                                found = true;
                                break;
                            }
                            // Explore neighbors (up, down, left, right)
                            const directions: i64[2][4] = [[-1,0],[1,0],[0,-1],[0,1]];
                            for dir in directions{
                                const ni = i + dir[0];
                                const nj = j + dir[1];
                                if ni >= 0 && ni < m && nj >= 0 && nj < n && !visited[ni*n+nj] && lines[ni][nj]!='#'{
                                    visited[ni*n+nj] = true;
                                    outgoing.push([ni,nj]);
                                }
                            }
                        }
                        if found {
                            break;
                        }
                        incomming.clear();
                        let tmp = incomming;
                        incomming .= outgoing;
                        outgoing .= tmp;
                        blk_res ++;
                    }
                }
            }
        }
        print("Block result:", blk_res);
        res *= blk_res;
    }
    print(res);
}