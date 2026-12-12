### NOTE: Throughout this code, the word "stinky" is 
### interchangeable with "picky". Due to a change in 
### naming midway through this work, the methods carry
### the old name, while the docstrings and the actual
### paper carry the new one. The method names should 
### be change in an upcoming iteration of this code.

"""
Given a number from 0 to (n+1)^(n-1)-1, returns 
the parking function corresponding to that number
via a bijection (not yet published) between those
two sets. This function is only used to generate 
the full set of parking functions so far.
"""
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

"""
Given a permutation as a list, determines if the
permutation can be obtained as the outcome of a 
picky parking function with pickiness r. The 
function does not return the graph or the parking
function, just a true/false value.
"""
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

"""
Generates all permutations that can be obtained
as outcomes of an r-picky parking function of 
length n with some friendship graph G.
"""
def all_stinky_outcomes(n, r):
    outs = Permutations(n-1)
    stinky_outs = []
    for p in outs:
        out = [1] + [i+1 for i in p]
        if outcome_is_stinky(out, r):
            stinky_outs.append(out)
    return stinky_outs

"""
Given a length n and pickiness r, produces the
minimal r-traceable graph for those parameters. 
Each graph that has n-long, r-picky parking functions
must contain a copy (up to labels) of this kind of
graph. 
The trace parameter takes a list containing a 
permutation in S_n and makes it the trace of the 
minimal r-traceable graph. The default behaviour 
is a random trace. 
"""
def minimal_rtraceable_graph(n, r, trace=False):
    import random
    if not trace:
        trace = random.shuffle([i+1 for i in range(n)])
    edges = []
    for i in range(n-r):
        edges = edges + list(Combinations(trace[i:i+r+1], 2, as_tuples=True))
    return Graph(edges)

"""
Given a parking preference in list form, 
a friendship graph G and pickiness r, 
determines whether the parking preference is 
an r-picky parking function over G.
"""
def pf_is_stinky(pf, graph, r):
    n = len(pf)
    out = [0]*n
    for i in range(n):
        fail = True
        for j in range(pf[i]-1, n):
            check_radius = []
            for k in range(1, r+1):
                left = max(0, j-k)
                right = min(j+k, n-1)
                check_radius.append(out[left] == 0 or out[left] in graph[i+1]) # Check if k spots to the left is good
                check_radius.append(out[right] == 0 or out[right] in graph[i+1]) # Check if k spots to the right is good
            if out[j] == 0 and all(check_radius):
                out[j] = i+1
                fail = False
                break
        if fail: 
            return False
    return True

"""
Given a friendship graph G and pickiness r, 
returns all r-picky parking functions over G.
"""
def all_stinky_pfs_for_graph(graph, r):
    n = graph.order()
    pfs = [numtopf(i,n) for i in range((n+1)^(n-1))]
    graph_pfs = []

    counter = 0         # TEMPORARY
    for pf in pfs:
        if pf_is_stinky(pf, graph, r):
            graph_pfs.append(pf)
        counter += 1         # TEMPORARY
        if counter % 1000 == 0:         # TEMPORARY
            print(counter, '/', (n+1)^(n-1))         # TEMPORARY
    return graph_pfs

# table = []
# for r in range(1, 9):
#     row = []
#     for n in range(1, 13):
#         count = len(all_stinky_outcomes(n,r))
#         print(n, r, count)
#         row.append(str(count))
#     table.append(' & '.join(row))
# print(' \\\\ \n'.join(table))

# pf = [1,2,1,2,1]
# graph = Graph([(1,4), (4,2), (2,5), (5,3), (3,1), (1,5), (5,4)])
# print(pf_is_stinky(pf, graph, 2))
graph = minimal_rtraceable_graph(7,2,trace=[3,7,1,4,5,6,2])
ppfs = all_stinky_pfs_for_graph(graph, 2)
print(*ppfs, sep="\n")
print(len(ppfs))