from sage.combinat.cartesian_product import CartesianProduct_iters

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
Given a parking preference in list form and a 
friendship graph G, determines whether the parking 
preference is a friendship parking function over G.
"""
def pf_is_friendly(pf, graph):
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


"""
Given a friendship graph G and pickiness r, 
returns all friendship parking functions over G.
"""
def all_pfs_for_graph(graph):
    n = graph.order()
    pfs = [numtopf(i,n) for i in range((n+1)^(n-1))]
    graph_pfs = []

    for pf in pfs:
        if pf_is_friendly(pf, graph):
            graph_pfs.append(pf)
    return graph_pfs

"""
Given a parking function, determines all the path
graphs on n vertices which can be a friendship
graph for the parking function.
"""
def all_paths_for_pf(pf):
    n = len(pf)
    labelings = list(Permutations(n))
    paths = []
    for label in labelings:
        graph = Graph([(label[i], label[i+1]) for i in range(n-1)])
        if pf_is_friendly(pf, graph):
            paths.append(label)
    return paths

"""
Returns the outcome of a standard parking function.
"""
def outcome(pf):
    n = len(pf)
    outcome = [0]*n
    for i in range(n):
        for j in range(pf[i]-1, n):
            if not outcome[j]:
                outcome[j] = i+1
                break
    return outcome


"""
Returns the outcome of a friendship parking function
over the frienship graph G.
"""
def friendship_outcome(pf, graph):
    n = len(pf)
    out = [0]*n
    for i in range(n):
        for j in range(pf[i]-1, n):
            if j == 0 and (out[j+1] == 0 or out[j+1] in graph.neighbors(i+1)):
                out[j] = i+1
                break
            elif j == n-1 and (out[j-1] == 0 or out[j-1] in graph.neighbors(i+1)):
                out[j] = i+1
                break
            elif not out[j] and (out[j-1] == 0 or out[j-1] in graph.neighbors(i+1)) and (out[j+1] == 0 or out[j+1] in graph.neighbors(i+1)):
                out[j] = i+1
                break
    return out

# This should produce outcomes over ALL GRAPHS, so you should NOT generate the graphs!
# Test on pf = (1,1,1,...,1) - should get "involutions" (see Aditya's proof)
# This will encode some (general?) rule about outcomes
# UNFINISHED!!!!!!!!!!!!!
def all_friendship_outcomes(pf):
    n = len(pf)
    perms = Permutations(n)
    cands = []
    for p in perms:
        indices = sorted(list(zip(list(p), list(range(n)))))
        if all([pf[i] <= indices[i][1]+1 for i in range(n)]):
            cands.append(list(p))
    return cands

"""
Given a parking function, determines the displacement
of each car, i.e. how far it ended up parking from its
preferred spot.
"""
def displacement(pf):
    out = outcome(pf)
    tagged = sorted(list(zip(out, list(range(len(pf))))))
    return [tagged[i][1]+1 - pf[i] for i in range(len(pf))]

"""
Given a permutation, determines all standard parking 
functions whose outcome is that permutation.
"""
def preimage(perm):
    n = len(perm)
    options = [[] for i in range(n)]
    for i in range(n):
        for j in range(i, -1, -1):
            if perm[j] <= perm[i]:
                options[perm[i]-1].append(j+1)
            else:
                break
    prefs = list(cartesian_product(options))
    return prefs

"""
Given a permutation, determines all friendhsip parking 
functions whose outcome is that permutation.
"""
def friendship_preimage(perm, graph):
    n = len(perm)
    options = [[] for i in range(n)]
    for i in range(n):
        for j in range(i, -1, -1):
            if (perm[j] <= perm[i]):
                options[perm[i]-1].append(j+1)
            elif (perm[j+1] <= perm[i]) and (perm[j+1] not in graph.neighbors(perm[i], closed=True)):
                options[perm[i]-1].append(j+1)
            elif (j > 0) and (perm[j-1] <= perm[i]) and (perm[j-1] not in graph.neighbors(perm[i], closed=True)):
                options[perm[i]-1].append(j+1)
            else:
                break
    prefs = list(cartesian_product(options))
    return prefs

candidates = all_friendship_outcomes([3,1,4,4,1])
#print(len(candidates))
print(*candidates, sep="\n")
#print(friendship_outcome([1,1,1,1], Graph([(1,3), (3,2), (2,4)])))