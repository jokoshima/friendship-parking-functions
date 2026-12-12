def numtopf(num, n=False):
    if not n:
        k = 1
        while (k+1)^(k-1) < num:
            k += 1
        n = k
    digits = [(num//((n+1)^j))%(n+1) for j in range(n-1)]
    digits.reverse()
    pps = [[(i+1+sum(digits[0:j]))%(n+1) for j in range(n)] for i in range(n)]
    for pp in pps:
        wipp = sorted(pp)
        ispf = all([wipp[i] <= i+1 for i in range(n)])
        if 0 not in wipp and ispf:
            return pp
    return "ERROR"

def outcome_is_stinky(out, r):
    n = len(out)
    valid = True
    indices = [pair[1] for pair in sorted(list(zip(out, list(range(n)))))]
    street = [1] + [0]*(n-1)

    # Keys are positions, values are sets of cars within radius of position
    # Should ideally be filled out dynamically in the for - easy to check conditions
    cars_in_radius = {i:set() for i in range(n)}
    # See if you can remove this for by starting the big for at 0
    for i in range(min(r+1, n)):
        cars_in_radius[i].add(1)

    for i in range(1, n):
        #print(cars_in_radius)
        empties = [j for j in range(indices[i]) if street[j] == 0]
        # We need (not <=) instead of (>) because our landing spot might have friendly cars to its right 
        # {} !> {}, so this also checks if this spot is not too far away from everyone
        conds = [not (cars_in_radius[e] <= cars_in_radius[indices[i]]) for e in empties]
        
        if all(conds):
            street[indices[i]] = i+1
            for j in range(max(indices[i]-r, 0), min(indices[i]+r+1, n)):
                cars_in_radius[j].add(i+1)
        else:
            valid = False
            break
    return valid

def all_stinky_outcomes(n, r):
    outs = Permutations(n-1)
    stinky_outs = []
    for p in outs:
        out = [1] + [i+1 for i in p]
        if outcome_is_stinky(out, r):
            stinky_outs.append(out)
    return stinky_outs

def minimal_rtraceable_graph(n, r):

### NOT DONE, REMAKE FOR STINKY FROM FRIENDLY
def pf_is_stinky(pf, graph):
    n = len(pf)
    out = [0]*n
    for i in range(n):
        fail = True
        for j in range(pf[i]-1, n):
            left = max(0, j-1)
            right = min(j+1, n-1)
            if out[j] == 0 and (out[left] == 0 or out[left] in graph[i+1]) and (out[right] == 0 or out[right] in graph[i+1]):
                out[j] = i+1
                fail = False
                break
        if fail: 
            return False
    return True

def all_stinky_pfs_for_graph(graph):
    n = graph.order()
    pfs = [numtopf(i,n) for i in range((n+1)^(n-1))]
    graph_pfs = []

    for pf in pfs:
        if pf_is_stinky(pf, graph):
            graph_pfs.append(pf)
    return graph_pfs

table = []
for r in range(1, 9):
    row = []
    for n in range(1, 13):
        count = len(all_stinky_outcomes(n,r))
        print(n, r, count)
        row.append(str(count))
    table.append(' & '.join(row))
print(' \\\\ \n'.join(table))
#print(all_stinky_outcomes(5,2))