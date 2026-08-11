-- snippets/cpp.lua
-- Custom competitive-programming templates, loaded by plugins/luasnip.lua.
-- Type the trigger word in a .cpp file and hit your completion-accept
-- key (blink.cmp's default is usually <C-y> or <Tab>, whatever you've
-- kept from LazyVim's blink keymap preset).
--
-- Triggers: dsu, fenwick, segtree, dijkstra, binpow

local ls = require("luasnip")
local s = ls.snippet
local t = ls.text_node
local i = ls.insert_node

ls.add_snippets("cpp", {

  ----------------------------------------------------------------
  -- Disjoint Set Union (Union-Find) with path compression + rank
  ----------------------------------------------------------------
  s("dsu", {
    t({
      "struct DSU {",
      "    vector<int> par, rnk, sz;",
      "    DSU(int n) : par(n), rnk(n, 0), sz(n, 1) {",
      "        iota(par.begin(), par.end(), 0);",
      "    }",
      "    int find(int x) {",
      "        return par[x] == x ? x : par[x] = find(par[x]);",
      "    }",
      "    bool unite(int x, int y) {",
      "        x = find(x), y = find(y);",
      "        if (x == y) return false;",
      "        if (rnk[x] < rnk[y]) swap(x, y);",
      "        par[y] = x;",
      "        sz[x] += sz[y];",
      "        if (rnk[x] == rnk[y]) rnk[x]++;",
      "        return true;",
      "    }",
      "    bool same(int x, int y) { return find(x) == find(y); }",
      "    int size(int x) { return sz[find(x)]; }",
      "};",
      "",
      "DSU ",
    }),
    i(1, "dsu"),
    t("("),
    i(2, "n"),
    t(");"),
    i(0),
  }, { desc = "Disjoint Set Union template" }),

  ----------------------------------------------------------------
  -- Fenwick Tree / Binary Indexed Tree (0-indexed interface)
  ----------------------------------------------------------------
  s("fenwick", {
    t({
      "struct Fenwick {",
      "    int n;",
      "    vector<int> bit;",
      "    Fenwick(int n) : n(n), bit(n + 1, 0) {}",
      "    void update(int i, int val) {",
      "        for (++i; i <= n; i += i & (-i)) bit[i] += val;",
      "    }",
      "    int query(int i) { // prefix sum [0, i]",
      "        int res = 0;",
      "        for (++i; i > 0; i -= i & (-i)) res += bit[i];",
      "        return res;",
      "    }",
      "    int query(int l, int r) { // sum [l, r]",
      "        return query(r) - (l ? query(l - 1) : 0);",
      "    }",
      "};",
      "",
      "Fenwick ",
    }),
    i(1, "fen"),
    t("("),
    i(2, "n"),
    t(");"),
    i(0),
  }, { desc = "Fenwick / BIT template" }),

  ----------------------------------------------------------------
  -- Iterative Segment Tree, point update + range sum query
  ----------------------------------------------------------------
  s("segtree", {
    t({
      "struct SegTree {",
      "    int n;",
      "    vector<int> tree;",
      "    SegTree(int n) : n(n), tree(2 * n, 0) {}",
      "    void build(vector<int> &a) {",
      "        for (int i = 0; i < n; i++) tree[n + i] = a[i];",
      "        for (int i = n - 1; i > 0; i--) tree[i] = tree[2 * i] + tree[2 * i + 1];",
      "    }",
      "    void update(int pos, int val) {",
      "        for (tree[pos += n] = val; pos > 1; pos >>= 1)",
      "            tree[pos >> 1] = tree[pos] + tree[pos ^ 1];",
      "    }",
      "    int query(int l, int r) { // sum on [l, r)",
      "        int res = 0;",
      "        for (l += n, r += n; l < r; l >>= 1, r >>= 1) {",
      "            if (l & 1) res += tree[l++];",
      "            if (r & 1) res += tree[--r];",
      "        }",
      "        return res;",
      "    }",
      "};",
      "",
      "SegTree ",
    }),
    i(1, "seg"),
    t("("),
    i(2, "n"),
    t(");"),
    i(0),
  }, { desc = "Iterative segment tree (range sum)" }),

  ----------------------------------------------------------------
  -- Dijkstra, adjacency list of {neighbor, weight}, uses your
  -- existing OO constant from CPP.cpp as "infinity"
  ----------------------------------------------------------------
  s("dijkstra", {
    t({
      "vector<int> dijkstra(int src, vector<vector<pair<int,int>>> &adj) {",
      "    int n = adj.size();",
      "    vector<int> dist(n, OO);",
      "    priority_queue<pair<int,int>, vector<pair<int,int>>, greater<>> pq;",
      "    dist[src] = 0;",
      "    pq.push({0, src});",
      "    while (!pq.empty()) {",
      "        auto [d, u] = pq.top(); pq.pop();",
      "        if (d > dist[u]) continue;",
      "        for (auto &[v, w] : adj[u]) {",
      "            if (dist[u] + w < dist[v]) {",
      "                dist[v] = dist[u] + w;",
      "                pq.push({dist[v], v});",
      "            }",
      "        }",
      "    }",
      "    return dist;",
      "}",
    }),
    i(0),
  }, { desc = "Dijkstra shortest path" }),

  ----------------------------------------------------------------
  -- Binary exponentiation (modular power) — bonus, comes up
  -- constantly alongside the above four
  ----------------------------------------------------------------
  s("binpow", {
    t({
      "int binpow(int a, int b, int m) {",
      "    a %= m;",
      "    int res = 1;",
      "    while (b > 0) {",
      "        if (b & 1) res = res * a % m;",
      "        a = a * a % m;",
      "        b >>= 1;",
      "    }",
      "    return res;",
      "}",
    }),
    i(0),
  }, { desc = "Binary exponentiation (mod power)" }),

})
