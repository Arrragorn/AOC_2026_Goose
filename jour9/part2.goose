import os;

enum Circuit {O, X, U, UX}
fn main(){
    const filename = "jour9/input.txt";
	var out: u8[>..] = [];
    var n =0; //columns
    //right, top, left, down
    const right=0;
    const up=1;
    const left=2;
    const down=3;
    let mainframe: Circuit[4][>..] = [];
	guard read_file(filename,out) else { print("cannot read ", filename); exit(1);}
    each_split(out,'\n'){ l =>
        let l = trim(l);
        n = l.len;
        for c in l{
            const component = match c{
                //      RIGHT     UP        LEFT      DOWN  
                'F' => [Circuit.O,Circuit.X,Circuit.X,Circuit.O],
                'L' => [Circuit.O,Circuit.O,Circuit.X,Circuit.X],
                'J' => [Circuit.X,Circuit.O,Circuit.O,Circuit.X],
                '7' => [Circuit.X,Circuit.X,Circuit.O,Circuit.O],
                '|' => [Circuit.X,Circuit.O,Circuit.X,Circuit.O],
                '-' => [Circuit.O,Circuit.X,Circuit.O,Circuit.X],
                '#' => [Circuit.X,Circuit.X,Circuit.X,Circuit.X],
                _ => [Circuit.U,Circuit.U,Circuit.U,Circuit.U],
            };
            mainframe.push(component);
        }
    }
    const n =n;
    const m = mainframe.len/n;
    const nei_offset = [1,-n,-1,n];
    //rationnalize
    for i in 0..m{
        for j in 0..n{
            const idx = get_idx(i,j,n);
            if i==0{ //top row
                mainframe[idx][up] = Circuit.X;
            }
            if i==m-1{ //bottom row
                mainframe[idx][down] = Circuit.X;
            }
            if j==0{ //left row
                mainframe[idx][left] = Circuit.X;
            }
            if j==n-1{ //right row
                mainframe[idx][right] = Circuit.X;
            }
            //force edges
            for dir in 0..4{
                if mainframe[idx][dir] == Circuit.U{
                    mainframe[idx][dir] = mainframe[idx+nei_offset[dir]][(dir+2)%4];
                }
            }
        }
    }

    recursive fn dfs(idx: i64){
        var unknown_count=0;
        var pass_count=0;
        var block_count=0;
        for dir in 0..4{
            if mainframe[idx][dir] == Circuit.U{
                unknown_count++;
            }else if mainframe[idx][dir] == Circuit.O{
                pass_count++;
            }else{
                block_count++;
            }
        }
        if unknown_count>0{
            if pass_count==2{
                for dir in 0..4{
                    if mainframe[idx][dir] == Circuit.U{
                        mainframe[idx][dir] = Circuit.X;
                        mainframe[idx+nei_offset[dir]][(dir+2)%4] = Circuit.X;
                        dfs(idx+nei_offset[dir]);
                    }
                }
            }else if block_count==2{
                for dir in 0..4{
                    if mainframe[idx][dir] == Circuit.U{
                        mainframe[idx][dir] = Circuit.O;
                        mainframe[idx+nei_offset[dir]][(dir+2)%4] = Circuit.O;
                        dfs(idx+nei_offset[dir]);
                    }
                }
            }

        }
    }
    for i in 0..m{
        for j in 0..n{
            dfs(get_idx(i,j,n));
        }
    }



    recursive fn dfs2(idx: i64, prev_idx: i64,remaining: i64)->bool{
        if remaining==0{
            return true;
        }
        var unknown_count=0;
        var pass_count=0;
        var block_count=0;
        
        for dir in 0..4{
            if mainframe[idx][dir] == Circuit.U{
                unknown_count++;
            }else if mainframe[idx][dir] == Circuit.O{
                pass_count++;
            }else{
                block_count++;
            }
        }

        if unknown_count==0{
            for dir in 0..4{
                let new_idx = idx+nei_offset[dir];
                if mainframe[idx][dir] == Circuit.O && new_idx!=prev_idx{
                    return dfs2(new_idx,idx,remaining-1);
                }
            }
        }else if unknown_count==1{
            
        }
    }

    //dinic
    let levels : u64[>..] = [];
    levels.push_n(0,mainframe.len);



    let source = 1;
    let sink = 0;

    fn bfs_dinic()->bool{
        let incomming : i64[>..] = [];
        incomming.push(source);
        var head=0;
        levels[source]=1;

        while(head<incomming.len){
            let idx = incomming[head];
            head++;
            for dir in 0..4{
                let new_idx = idx+nei_offset[dir];
                if (mainframe[idx][dir] == Circuit.O || mainframe[idx][dir] == Circuit.U) && levels[new_idx]==0{
                    levels[new_idx] = levels[idx]+1;
                    incomming.push(new_idx);
                }
            }
        }
        return levels[sink]!=0;
    }

    recursive fn dfs_dinic(idx: i64, flow: i64)->i64{
        if idx==sink{
            return flow;
        }
        for dir in 0..4{
            let new_idx = idx+nei_offset[dir];
            if (mainframe[idx][dir] == Circuit.O || mainframe[idx][dir] == Circuit.U) && levels[new_idx]==levels[idx]+1{
                let pushed = dfs_dinic(new_idx, flow);
                if pushed>0{
                    return pushed;
                }
            }
        }
        return 0;
    }

    var res =0;
    for i in 0..m{
        for j in 0..n{
            /*  'F' => [Circuit.O,Circuit.X,Circuit.X,Circuit.O]=>0,
                'L' => [Circuit.O,Circuit.O,Circuit.X,Circuit.X]=>0,
                'J' =>[Circuit.X,Circuit.O,Circuit.O,Circuit.X],
                '7' => [Circuit.X,Circuit.X,Circuit.O,Circuit.O],
                '|' => [Circuit.X,Circuit.O,Circuit.X,Circuit.O],
                '-' => [Circuit.O,Circuit.X,Circuit.O,Circuit.X],
                _ =>*/

            /*  | takes 2 microseconds to print.
                - takes 3 microseconds to print.
                F takes 5 microseconds to print.
                7 takes 7 microseconds to print.
                L takes 11 microseconds to print.
                J takes 13 microseconds to print.*/
            let c = mainframe[get_idx(i,j,n)];
            let base = if c[0]!=Circuit.U && c[1]!=Circuit.U && c[2]!=Circuit.U && c[3]!=Circuit.U{
                if c[0]==Circuit.O{
                    if c[1]==Circuit.O{ // L
                        11
                    }else if c[2]==Circuit.O{ // -
                        3
                    }else{ // F
                        5
                    }
                }else{
                    if  c[1]==Circuit.X && c[2]==Circuit.X{ //#
                        0
                    }else if c[1]==Circuit.X{ // 7
                        7
                    }else if c[2]==Circuit.X{ // |
                        2
                    }else{ // J
                        13
                    }
                }
            }else{ // .
                0
            };
            res+=base*(1+i+1000*j);
        }
    }
    print(res);
}


fn get_idx(i: i64,j : i64,n: i64)->i64{
    i*n+j
}