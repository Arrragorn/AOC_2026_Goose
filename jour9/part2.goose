import os;

enum Circuit {O, X, U, S}
fn main(){
    const filename = "jour9/input.txt";
	var out: u8[>..] = [];
    var active=0;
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
        if l.len>0{ n = l.len; }
        for c in l{
            if c!='#'{ active++; }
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
    // Dinic: U is available, S is selected. O and X stay fixed.
    let levels: i64[>..] = [];
    let remaining: i64[>..] = [];
    let cursor: i64[>..] = [];
    let queue: i64[>..] = [];
    levels.push_n(0,mainframe.len);
    cursor.push_n(0,mainframe.len);

    fn even(idx: i64)->bool{
        return (idx/n + idx%n)%2==0;
    }

    fn residual(idx: i64)->Circuit{
        if even(idx){ return Circuit.U; }
        return Circuit.S;
    }

    // Return the level of the closest unsaturated odd cells.
    fn bfs_dinic()->i64{
        queue.clear();
        for idx in 0..mainframe.len{
            levels[idx]=0;
            cursor[idx]=0;
            if even(idx) && remaining[idx]>0{
                levels[idx]=1;
                queue.push(idx);
            }
        }
        var head=0;
        while head<queue.len{
            let idx=queue[head];
            head++;
            if !even(idx) && remaining[idx]>0{ return levels[idx]; }
            for dir in 0..4{
                if mainframe[idx][dir]!=residual(idx){ continue; }
                let next=idx+nei_offset[dir];
                if levels[next]==0{
                    levels[next]=levels[idx]+1;
                    queue.push(next);
                }
            }
        }
        return 0;
    }

    // Every grid edge has unit capacity, so one path pushes one unit.
    recursive fn dfs_dinic(idx: i64, target: i64)->bool{
        if levels[idx]==target{
            if remaining[idx]==0{ return false; }
            remaining[idx]--;
            return true;
        }
        while cursor[idx]<4{
            let dir=cursor[idx];
            cursor[idx]++;
            if mainframe[idx][dir]!=residual(idx){ continue; }
            let next=idx+nei_offset[dir];
            if levels[next]==levels[idx]+1 && dfs_dinic(next,target){
                let state=residual(next);
                mainframe[idx][dir]=state;
                mainframe[next][(dir+2)%4]=state;
                return true;
            }
        }
        return false;
    }

    // Tarjan on the residual grid. Saturated source and sink cannot
    // participate in alternating cycles.
    let order: i64[>..] = [];
    let low: i64[>..] = [];
    let component: i64[>..] = [];
    let stack: i64[>..] = [];
    order.push_n(0,mainframe.len);
    low.push_n(0,mainframe.len);
    component.push_n(0,mainframe.len);

    recursive fn tarjan(idx: i64, number: i64)->i64{
        order[idx]=number;
        low[idx]=number;
        stack.push(idx);
        var last=number;
        for dir in 0..4{
            if mainframe[idx][dir]!=residual(idx){ continue; }
            let next=idx+nei_offset[dir];
            if order[next]==0{
                last=tarjan(next,last+1);
                if low[next]<low[idx]{ low[idx]=low[next]; }
            }else if component[next]==-1 && order[next]<low[idx]{
                low[idx]=order[next];
            }
        }
        if low[idx]==order[idx]{
            while stack.len>0{
                let v=stack[stack.len-1];
                stack.pop();
                component[v]=idx;
                if v==idx{ break; }
            }
        }
        return last;
    }

    fn fix_edges()->i64{
        for idx in 0..mainframe.len{
            order[idx]=0;
            component[idx]=-1;
        }
        var last=0;
        for idx in 0..mainframe.len{
            if order[idx]==0{ last=tarjan(idx,last+1); }
        }
        var fixed=0;
        for idx in 0..mainframe.len{
            if !even(idx){ continue; }
            for dir in 0..4{
                let edge=mainframe[idx][dir];
                if edge!=Circuit.S && edge!=Circuit.U{ continue; }
                let next=idx+nei_offset[dir];
                if component[idx]!=component[next]{
                    let state=if edge==Circuit.S{ Circuit.O }else{ Circuit.X };
                    mainframe[idx][dir]=state;
                    mainframe[next][(dir+2)%4]=state;
                    fixed++;
                }
            }
        }
        return fixed;
    }

    // Label forced paths by flood fill. Only a spanning path may close.
    fn reject_cycles()->i64{
        for idx in 0..mainframe.len{ component[idx]=-1; }
        var rejected=0;
        for start in 0..mainframe.len{
            if component[start]!=-1{ continue; }
            queue.clear();
            queue.push(start);
            component[start]=start;
            var head=0;
            while head<queue.len{
                let idx=queue[head];
                head++;
                for dir in 0..4{
                    if mainframe[idx][dir]!=Circuit.O{ continue; }
                    let next=idx+nei_offset[dir];
                    if component[next]==-1{
                        component[next]=start;
                        queue.push(next);
                    }
                }
            }
            if queue.len==active || queue.len==1{ continue; }
            for idx in queue{
                for dir in 0..4{
                    let edge=mainframe[idx][dir];
                    if edge!=Circuit.U && edge!=Circuit.S{ continue; }
                    let next=idx+nei_offset[dir];
                    if component[next]==start{
                        mainframe[idx][dir]=Circuit.X;
                        mainframe[next][(dir+2)%4]=Circuit.X;
                        rejected++;
                    }
                }
            }
        }
        return rejected;
    }

    var round=0;
    while true{
        round++;
        for idx in 0..mainframe.len{ dfs(idx); }
        remaining.clear();
        var required = 0;
        for idx in 0..mainframe.len{
            var missing = 2;
            var blocked = 0;
            for edge in mainframe[idx]{
                if edge==Circuit.O{ missing--; }
                if edge==Circuit.X{ blocked++; }
            }
            if blocked==4{ missing=0; }
            remaining.push(missing);
            if even(idx){ required+=missing; }
        }

        var flow=0;
        var target=bfs_dinic();
        while target!=0{
            for idx in 0..mainframe.len{
                if levels[idx]!=1{ continue; }
                while remaining[idx]>0 && dfs_dinic(idx,target){
                    remaining[idx]--;
                    flow++;
                }
            }
            target=bfs_dinic();
        }
        if flow!=required{ print("Incomplete flow"); exit(1); }
        for missing in remaining{
            if missing!=0{ print("Incomplete flow"); exit(1); }
        }

        let fixed=fix_edges();
        let rejected=reject_cycles();
        print("Round ",round,"  flow ",flow,"  fixed ",fixed,"  rejected ",rejected);
        if fixed==0 && rejected==0{ break; }
        // Discard tentative choices before recomputing the flow.
        for idx in 0..mainframe.len{
            for dir in 0..4{
                if mainframe[idx][dir]==Circuit.S{ mainframe[idx][dir]=Circuit.U; }
            }
        }
    }

    // Each non-obstacle has degree two, so each component is a cycle.
    let visited: bool[>..] = [];
    visited.push_n(false,mainframe.len);
    var cycles=0;
    for start in 0..mainframe.len{
        if visited[start]{ continue; }
        var idx=start;
        var length=0;
        while !visited[idx]{
            visited[idx]=true;
            var next=idx;
            var degree=0;
            for dir in 0..4{
                let edge=mainframe[idx][dir];
                if edge==Circuit.O || edge==Circuit.S{
                    degree++;
                    let neighbor=idx+nei_offset[dir];
                    if !visited[neighbor]{ next=neighbor; }
                }
            }
            if degree==0{ break; }
            if degree!=2{ print("Invalid degree at ",idx); exit(1); }
            length++;
            idx=next;
        }
        if length>0{ cycles++; }
    }
    print("Cycles: ",cycles);
    if cycles!=1{ return; }

    for idx in 0..mainframe.len{
        for dir in 0..4{
            if mainframe[idx][dir]==Circuit.S{ mainframe[idx][dir]=Circuit.O; }
            if mainframe[idx][dir]==Circuit.U{ mainframe[idx][dir]=Circuit.X; }
        }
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