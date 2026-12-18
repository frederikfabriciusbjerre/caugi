# Changelog

## caugi (development version)

### New Features

- [`knowledge()`](https://caugi.org/dev/reference/knowledge.md) holds
  background knowledge about a graph: required edges (`A %-->% B`),
  forbidden edges (`!(A %-->% B)`), tiers and exogenous nodes. caugi’s
  verbs edit it, with a `status` argument for the edge verbs, and
  [`set_tiers()`](https://caugi.org/dev/reference/set_tiers.md) and
  [`set_exogenous()`](https://caugi.org/dev/reference/set_tiers.md)
  replace its tiers and exogenous nodes.

- `orient(cg, bk)` applies background knowledge to a DAG, PDAG, CPDAG or
  MPDAG, `holds(cg, bk)` checks it, and `dag_to_mpdag(dag, bk)` gives
  the MPDAG of a DAG and background knowledge.

- `has_edge(cg, X, Y)` checks whether any edge joins `X` and `Y`.

- [`markov_blanket()`](https://caugi.org/dev/reference/markov_blanket.md)
  accepts PAGs, reading the blanket off a member MAG.

- `markov_equivalent(cg1, cg2)` checks whether two DAGs or CPDAGs are
  Markov equivalent, by comparing their CPDAGs
  ([\#442](https://github.com/frederikfabriciusbjerre/caugi/issues/442)).

- [`dag_to_cpdag()`](https://caugi.org/dev/reference/dag_to_cpdag.md)
  returns the CPDAG of a DAG’s Markov equivalence class
  ([\#441](https://github.com/frederikfabriciusbjerre/caugi/issues/441)).

- `cg[c("A", "B")]` gives the subgraph on nodes `A` and `B`, as
  [`subgraph()`](https://caugi.org/dev/reference/subgraph.md) does;
  numeric indices select by position
  ([\#447](https://github.com/frederikfabriciusbjerre/caugi/issues/447)).

- Built-in reverse edges `<--`, `<-o` and `o--` complete the nine
  endpoint combinations
  ([\#443](https://github.com/frederikfabriciusbjerre/caugi/issues/443)).
  They are stored as the mirrored `-->`, `o->` and `--o`, so
  `caugi(B %<--% A) == caugi(A %-->% B)`, and every conversion and
  comparison treats them alike. Registering a custom `<--` now errors,
  as it is built in.

- [`as_caugi()`](https://caugi.org/dev/reference/as_caugi.md) now reads
  a data.frame or data.table edge list with columns `from`, `edge` and
  `to`, such as the output of
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) or
  [`edges()`](https://caugi.org/dev/reference/edges.md). Rows with an
  `NA` edge are read as isolated nodes.
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) records
  the graph class in a `"graph_class"` attribute, which
  [`as_caugi()`](https://caugi.org/dev/reference/as_caugi.md) uses when
  `class` is not given, so `as_caugi(as.data.frame(cg)) == cg`
  ([\#529](https://github.com/frederikfabriciusbjerre/caugi/issues/529),
  [\#530](https://github.com/frederikfabriciusbjerre/caugi/issues/530)).

- [`as_caugi()`](https://caugi.org/dev/reference/as_caugi.md) keeps
  `class = "PAG"` for mark-coded matrices and dagitty objects instead of
  returning `"UNKNOWN"`, and reads PAGs from data.frames. PAGs
  round-trip through
  [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html),
  [`write_caugi()`](https://caugi.org/dev/reference/write_caugi.md),
  [`write_graphml()`](https://caugi.org/dev/reference/write_graphml.md)
  and their readers. The JSON schema lists the `"PAG"` class.

- [`dag_to_pag()`](https://caugi.org/dev/reference/dag_to_pag.md)
  returns the PAG a DAG induces over its observed nodes after
  marginalizing `latents` and conditioning on `selection`.

- [`m_separated()`](https://caugi.org/dev/reference/m_separated.md) and
  [`minimal_separator()`](https://caugi.org/dev/reference/minimal_separator.md)
  accept PAGs. Both run on a member MAG from
  [`pag_to_mag()`](https://caugi.org/dev/reference/pag_to_mag.md), which
  is exact since every member encodes the same m-separations.

- Queries work on `"PAG"` graphs:
  [`parents()`](https://caugi.org/dev/reference/parents.md),
  [`children()`](https://caugi.org/dev/reference/children.md),
  [`neighbors()`](https://caugi.org/dev/reference/neighbors.md) (every
  mode), [`ancestors()`](https://caugi.org/dev/reference/ancestors.md),
  [`descendants()`](https://caugi.org/dev/reference/descendants.md),
  [`anteriors()`](https://caugi.org/dev/reference/anteriors.md),
  [`posteriors()`](https://caugi.org/dev/reference/posteriors.md) and
  [`exogenous()`](https://caugi.org/dev/reference/exogenous.md) follow
  definite marks, so edges with a circle endpoint only count for
  `mode = "partial"`.

- [`pag_to_mag()`](https://caugi.org/dev/reference/pag_to_mag.md)
  returns a MAG from the Markov equivalence class a PAG represents
  (Zhang 2008, Theorem 2).

- New `"PAG"` (Partial Ancestral Graph) class, with selection bias in
  scope, so all six edge types `-->`, `---`, `<->`, `o-o`, `--o` and
  `o->` are allowed. The class is validated completely: a graph carries
  it only if its marks are exactly the invariant marks of some MAG’s
  Markov equivalence class, which
  [`is_pag()`](https://caugi.org/dev/reference/is_pag.md) checks.
  [`mag_to_pag()`](https://caugi.org/dev/reference/mag_to_pag.md)
  returns this class, and
  [`subgraph()`](https://caugi.org/dev/reference/subgraph.md) drops it
  to `"UNKNOWN"` when the induced subgraph is no longer a PAG.

- [`mag_to_pag()`](https://caugi.org/dev/reference/mag_to_pag.md)
  returns the PAG of a MAG’s Markov equivalence class, using Zhang’s
  complete orientation rules R1-R10.

- [`is_visible_edge()`](https://caugi.org/dev/reference/is_visible_edge.md)
  checks whether a directed edge in a MAG is visible (Zhang 2008,
  Definition 8), which rules out latent confounding of its two ends. On
  a PAG it checks definite visibility, i.e. visibility in every member
  MAG.

- [`as_adjacency()`](https://caugi.org/dev/reference/as_adjacency.md)
  gains `coding = "marks"`, which writes the `amat.pag` mark coding that
  [`as_caugi()`](https://caugi.org/dev/reference/as_caugi.md) reads
  back, so graphs with `<->`, `o->`, `--o` and `o-o` edges can go
  through a matrix. Self-loops and parallel edges, which one matrix
  entry cannot hold, are an error.

- [`as.data.frame()`](https://rdrr.io/r/base/as.data.frame.html) method
  for `caugi` objects, returning the edge list as a plain data.frame
  with one extra row per isolated node (`edge` and `to` are `NA`).
  [`caugi()`](https://caugi.org/dev/reference/caugi.md) reads such rows
  back as isolated nodes, so `caugi(edges_df = as.data.frame(cg))` keeps
  every node
  ([\#446](https://github.com/frederikfabriciusbjerre/caugi/issues/446)).

- [`summary()`](https://rdrr.io/r/base/summary.html) method for `caugi`
  objects, giving the class, the number of nodes and edges, and edge
  counts by type
  ([\#445](https://github.com/frederikfabriciusbjerre/caugi/issues/445)).

- `caugi_options(reset = TRUE)` resets all options to their defaults.
  `caugi_options(caugi_default_options())` did not, since it only merges
  into the current options and so keeps keys that are not in the
  defaults.
  [`caugi_default_options()`](https://caugi.org/dev/reference/caugi_default_options.md)
  is therefore deprecated.

- [`adjustment_set()`](https://caugi.org/dev/reference/adjustment_set.md)
  now accepts several treatments `X` and outcomes `Y` for every `type`.
  `type = "optimal"` returns the O-set of Henckel, Perković &
  Maathuis (2022) for node sets. As in their Remark 3.14 and
  [`pcalg::optAdjSet()`](https://rdrr.io/pkg/pcalg/man/optAdjSet.html),
  nodes of `Y` that are not descendants of `X` are dropped, since the
  total effect on them is zero. A dropped node can itself be in the
  returned set, e.g. `Y2` for `X --> Y1 <-- Y2`.

- [`is_valid_backdoor()`](https://caugi.org/dev/reference/adjustment_deprecated.md),
  [`all_backdoor_sets()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and [`d_separated()`](https://caugi.org/dev/reference/d_separated.md)
  now accept several treatments `X` and outcomes `Y` on DAGs. The
  back-door functions use the generalized back-door criterion of
  Maathuis & Colombo (2015, Def. 3.7): `Z` contains no descendant of
  `X`, and for each treatment `Xi`, `Z` together with the other
  treatments blocks every back-door path from `Xi` to `Y`. With one
  treatment and one outcome this is Pearl’s back-door criterion, so
  single-pair results are unchanged.
  [`is_valid_backdoor()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  is now linear in the graph size; it was cubic in the number of parents
  of `X`.

- [`all_adjustment_sets()`](https://caugi.org/dev/reference/all_adjustment_sets.md)
  enumerates the adjustment sets of a DAG or an ADMG.
  `type = "adjustment"` (the default) uses the generalized adjustment
  criterion, which is complete and is new for DAGs; `type = "backdoor"`
  uses the generalized back-door criterion on DAGs, as
  [`all_backdoor_sets()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  did. The two differ when a valid set holds a descendant of `X` off the
  causal paths
  ([\#354](https://github.com/frederikfabriciusbjerre/caugi/issues/354)).

- [`is_valid_adjustment()`](https://caugi.org/dev/reference/is_valid_adjustment.md)
  checks whether a set is a valid adjustment set in a DAG or an ADMG.
  `type = "adjustment"` (the default) uses the generalized adjustment
  criterion, which is complete and is new for DAGs; `type = "backdoor"`
  uses the generalized back-door criterion on DAGs, as
  [`is_valid_backdoor()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  did
  ([\#355](https://github.com/frederikfabriciusbjerre/caugi/issues/355)).

- [`latent_project()`](https://caugi.org/dev/reference/latent_project.md)
  also takes ADMGs, so latents can be projected out of a graph that
  already has bidirected edges, or in several steps
  ([\#353](https://github.com/frederikfabriciusbjerre/caugi/issues/353)).

### Performance Improvements

- [`all_backdoor_sets()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  tests each candidate set as it generates it, and keeps only the
  back-door sets. It used to build every subset up to `max_size` in
  memory first
  ([\#399](https://github.com/frederikfabriciusbjerre/caugi/issues/399)).

- [`condition_marginalize()`](https://caugi.org/dev/reference/condition_marginalize.md)
  is now polynomial instead of exponential. It tried every subset of the
  remaining nodes as a separating set for each pair; now one
  m-separation test per pair decides adjacency (Richardson and Spirtes
  2002, Theorem 4.2(iv)). A 23-node DAG took 150 seconds; it now takes
  0.04 seconds
  ([\#397](https://github.com/frederikfabriciusbjerre/caugi/issues/397)).

- [`is_mag()`](https://caugi.org/dev/reference/is_mag.md) is now
  polynomial instead of exponential. It tried every subset of the other
  nodes as a separating set for each non-adjacent pair. A pair has no
  separating set exactly when a collider path joins it inside its
  anterior set (Richardson and Spirtes 2002, Theorem 4.2), and a search
  along `<->` edges finds that path. A 20-node graph could take seconds;
  a 5,000-node one now takes a fraction of a second
  ([\#398](https://github.com/frederikfabriciusbjerre/caugi/issues/398)).

- A graph is validated against its class once, not twice. Building a
  `caugi` validated the class by constructing its typed view, then threw
  the view away, so the first query built and validated it again. The
  view is now kept. This halves the cost of graphs whose check is
  expensive, such as CPDAGs and MPDAGs.

### Improvements

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) uses white
  node fills, 2 mm arrowheads, and rounded gray outlines around tiers by
  default.

- [`caugi_options()`](https://caugi.org/dev/reference/caugi_options.md)
  checks what it sets: an unknown option name, or a value of another
  kind than its default, such as a string for a number, now errors
  instead of being stored and failing later
  ([\#437](https://github.com/frederikfabriciusbjerre/caugi/issues/437)).

- “graph is not a CPDAG” errors now name the culprit when it is a
  chordless cycle in a chain component,
  e.g. `A --- B --- C --- D --- A`, or an arrow that is not strongly
  protected
  ([\#440](https://github.com/frederikfabriciusbjerre/caugi/issues/440)).

- “contains a directed cycle” errors for DAGs, PDAGs, ADMGs and
  ancestral graphs now print the cycle, e.g.
  `DAG contains a directed cycle: A -> B -> C -> A`
  ([\#439](https://github.com/frederikfabriciusbjerre/caugi/issues/439)).

- Errors from caugi’s Rust code and internal helpers no longer name the
  internal function that raised them, such as
  `Error in rs_resolve_class(session, class)`; they show only the
  message
  ([\#438](https://github.com/frederikfabriciusbjerre/caugi/issues/438)).

- [`adjustment_set()`](https://caugi.org/dev/reference/adjustment_set.md)
  returns `NULL` instead of an error when the requested construction
  finds no valid set: none exists, the parents of `X` are not valid
  (`type = "parents"`), or no node of `Y` is a descendant of `X`
  (`type = "optimal"`). Every “no set” answer is now `NULL`, as for
  overlapping `X` and `Y`, while `character(0)` still means adjusting
  for nothing is valid.

- [`neighbors()`](https://caugi.org/dev/reference/neighbors.md) defines
  every mode from edge endpoints
  ([\#385](https://github.com/frederikfabriciusbjerre/caugi/issues/385)).
  On UNKNOWN graphs, `"in"` and `"out"` no longer return the other end
  of `<->`, `o->` or `--o`, as a parent or child needs a tail at one end
  and an arrowhead at the other. `"partial"` takes a circle at either
  end, so it finds `o->` and `--o` seen from the end without the circle.
  Parallel edges, such as a bow, no longer list a neighbor twice. A mode
  the graph class has no edges for, such as `"undirected"` in a DAG,
  gives `NULL` instead of an error, in
  [`neighbors()`](https://caugi.org/dev/reference/neighbors.md),
  [`parents()`](https://caugi.org/dev/reference/parents.md),
  [`children()`](https://caugi.org/dev/reference/children.md) and
  [`spouses()`](https://caugi.org/dev/reference/spouses.md).
  [`parents()`](https://caugi.org/dev/reference/parents.md) and
  [`children()`](https://caugi.org/dev/reference/children.md) now work
  on UNKNOWN graphs, as
  [`neighbors()`](https://caugi.org/dev/reference/neighbors.md) with
  `mode = "in"` and `"out"`.

### Bug Fixes

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) separates
  parallel edges with gentle curves
  ([\#426](https://github.com/frederikfabriciusbjerre/caugi/issues/426)).

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) accounts for
  label font settings when sizing nodes
  ([\#431](https://github.com/frederikfabriciusbjerre/caugi/issues/431)).

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) draws
  self-loops as visible curves beside their nodes
  ([\#423](https://github.com/frederikfabriciusbjerre/caugi/issues/423)).

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) separates
  nearby nodes in automatic Sugiyama, Fruchterman-Reingold, and
  Kamada-Kawai layouts, then fits and centers the adjusted graph in the
  drawing panel
  ([\#664](https://github.com/frederikfabriciusbjerre/caugi/issues/664)).

- An AG built with `simple = FALSE` no longer accepts a self-loop such
  as `A --- A` or `A <-> A`; only UNKNOWN graphs can have self-loops.
  The ADMG self-loop error names the node instead of giving its index.

- caugi builds on Windows with Rust 1.100 or later, which needs the
  `synchronization` library at link time.

- [`write_dot()`](https://caugi.org/dev/reference/write_dot.md) and
  [`write_mermaid()`](https://caugi.org/dev/reference/write_mermaid.md)
  write UTF-8 in every locale. Under a non-UTF-8 locale they lost
  non-ASCII node names
  ([\#417](https://github.com/frederikfabriciusbjerre/caugi/issues/417)).

- [`to_mermaid()`](https://caugi.org/dev/reference/to_mermaid.md) keeps
  isolated nodes when the graph has edges. A node whose name Mermaid
  can’t read as an ID, such as `my var` or `end`, is written as
  `nK["name"]` with a generated ID, not as an ID Mermaid rejects
  ([\#413](https://github.com/frederikfabriciusbjerre/caugi/issues/413)).

- Every exporter refuses edges with a custom glyph from
  [`register_caugi_edge()`](https://caugi.org/dev/reference/register_caugi_edge.md),
  as none can record what the glyph means.
  [`to_dot()`](https://caugi.org/dev/reference/to_dot.md),
  [`to_mermaid()`](https://caugi.org/dev/reference/to_mermaid.md),
  [`as_igraph()`](https://caugi.org/dev/reference/as_igraph.md) and
  [`as_bnlearn()`](https://caugi.org/dev/reference/as_bnlearn.md) wrote
  them as plain arrows, reversed them or dropped them, and
  [`write_caugi()`](https://caugi.org/dev/reference/write_caugi.md) and
  [`write_graphml()`](https://caugi.org/dev/reference/write_graphml.md)
  wrote files that only a session with the same glyph registered could
  read
  ([\#404](https://github.com/frederikfabriciusbjerre/caugi/issues/404)).

- [`generate_graph()`](https://caugi.org/dev/reference/generate_graph.md)
  no longer draws an unused node order, so a given seed now gives a
  different graph than before.

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) errors when
  a `size`, `padding`, `lwd`, `arrow_size` or `circle_size` in
  `node_style` or `edge_style` is not a number, or is negative (`size`
  must be positive). They were drawn as given, and a string such as
  `padding = "2"` was converted silently.

- [`aid()`](https://caugi.org/dev/reference/aid.md) returns 0 for graphs
  with fewer than two nodes, as
  [`hd()`](https://caugi.org/dev/reference/hd.md) and
  [`shd()`](https://caugi.org/dev/reference/shd.md) do, instead of
  erroring.

- [`simulate_data()`](https://caugi.org/dev/reference/simulate_data.md)
  checks `coef_range` and `error_sd`, which were used unchecked, and
  centers a constant column under `standardize = TRUE` instead of
  filling it with `NaN`.

- [`is_valid_adjustment_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and
  [`all_adjustment_sets_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  error when `X` or `Y` names no nodes, as
  [`adjustment_set()`](https://caugi.org/dev/reference/adjustment_set.md)
  does. They returned `TRUE` and `list(character(0))`.

- [`shd()`](https://caugi.org/dev/reference/shd.md) counts each edge
  between a pair of nodes. A pair with two edges, such as `A --> B` and
  `A <-> B` from
  [`latent_project()`](https://caugi.org/dev/reference/latent_project.md),
  was compared by one edge on each side, so `shd(g, g)` could be 1 and
  `shd(g1, g2)` could differ from `shd(g2, g1)`. Now a missing, extra or
  differently typed edge adds 1, so that pair is 1 from `A --> B` and 2
  from no edge
  ([\#389](https://github.com/frederikfabriciusbjerre/caugi/issues/389)).

- [`skeleton()`](https://caugi.org/dev/reference/skeleton.md) works on
  every graph class, as its documentation said: every edge becomes
  `---`, parallel edges become one and self-loops are dropped. It only
  accepted DAGs and PDAGs
  ([\#444](https://github.com/frederikfabriciusbjerre/caugi/issues/444)).

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) now honors
  `asp` on rectangular panels. With `asp = 1`, one unit has the same
  physical length on both axes
  ([\#425](https://github.com/frederikfabriciusbjerre/caugi/issues/425)).

- Plot compositions using `+`, `|`, and `/` now give equal space to all
  plots in the same row or column, while preserving mixed layouts
  ([\#434](https://github.com/frederikfabriciusbjerre/caugi/issues/434)).

- Symmetric edges (`---`, `<->`, `o-o`) match whichever way they are
  written
  ([\#392](https://github.com/frederikfabriciusbjerre/caugi/issues/392)).
  `remove_edges(cg, B %---% A)` removes `A --- B`,
  [`add_edges()`](https://caugi.org/dev/reference/caugi_verbs.md) leaves
  an edge already in the graph unchanged whichever way it is written,
  and [`set_edges()`](https://caugi.org/dev/reference/caugi_verbs.md)
  replaces a symmetric edge between the pair in any graph. A symmetric
  edge is stored from the node that comes first in `nodes(cg)`. Given
  both ways in one input, as in `caugi(A %---% B, B %---% A)`, it is
  still a duplicate and errors.

- [`write_graphml()`](https://caugi.org/dev/reference/write_graphml.md)
  and
  [`read_graphml()`](https://caugi.org/dev/reference/read_graphml.md)
  now write and read UTF-8, as the file declares. In a non-UTF-8 locale
  a node name such as `"æø"` came back as `"<U+00E6><U+00F8>"`.

- [`to_dot()`](https://caugi.org/dev/reference/to_dot.md) now writes a
  directed graph class with no edges (e.g. a DAG of isolated nodes) as
  `digraph`, not `graph`.

- [`read_caugi()`](https://caugi.org/dev/reference/read_caugi.md) and
  [`caugi_deserialize()`](https://caugi.org/dev/reference/caugi_deserialize.md)
  now say the input is not a valid caugi JSON document, and
  [`read_caugi()`](https://caugi.org/dev/reference/read_caugi.md) names
  the file, instead of only passing on the JSON parser’s message.

- Queries given an empty node vector,
  e.g. `descendants(cg, character(0))`, now say which argument is empty
  instead of “Expected non zero length”.

- [`all_backdoor_sets()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and
  [`all_adjustment_sets_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  now validate `max_size` in R, with a plain error instead of a message
  about the input having “been subtracted with 1”.

- [`remove_nodes()`](https://caugi.org/dev/reference/caugi_verbs.md) and
  [`remove_edges()`](https://caugi.org/dev/reference/caugi_verbs.md) now
  error on nodes that are not in the graph, as
  [`subgraph()`](https://caugi.org/dev/reference/subgraph.md) does,
  instead of silently ignoring them.

- [`generate_graph()`](https://caugi.org/dev/reference/generate_graph.md)
  now errors on a non-whole or non-numeric `n` or `m` instead of
  silently truncating it (e.g. `m = 2.7` gave 2 edges).

- Edge operators used on their own no longer keep the quotes on a string
  `from` node: `"my var" %-->% B` now has `from` `"my var"`, not
  `"\"my var\""`.

- `as_caugi(collapse = TRUE)` no longer mixes up node names that contain
  `.` (e.g. `"A.B"`+`"C"` and `"A"`+`"B.C"`), which dropped edges.

- [`as_caugi()`](https://caugi.org/dev/reference/as_caugi.md) reads a
  matrix containing the mark codes `2` or `3` in the `amat.pag` coding
  for every `class`, not only `"PAG"`. A MAG passed with `class = "AG"`
  used to come back as `-->` edges in both directions. A matrix with
  circle marks can now be read with `class = "UNKNOWN"`.

- [`is_valid_backdoor()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  now rejects a `Z` that contains a node of `Y`. It accepted, for
  example, `Z = "Y"` for `X <-- U --> Y`.

- Overlapping node sets are answered, not rejected
  ([\#387](https://github.com/frederikfabriciusbjerre/caugi/issues/387)).
  [`d_separated()`](https://caugi.org/dev/reference/d_separated.md) and
  [`m_separated()`](https://caugi.org/dev/reference/m_separated.md)
  document their convention: nodes of `Z` are dropped from `X` and `Y`
  first. Adjustment sets are defined for pairwise disjoint `X`, `Y` and
  `Z`, so the adjustment functions treat any other triple as not
  admissible:
  [`is_valid_backdoor()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and
  [`is_valid_adjustment_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  return `FALSE`,
  [`adjustment_set()`](https://caugi.org/dev/reference/adjustment_set.md)
  returns `NULL`, and
  [`all_backdoor_sets()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and
  [`all_adjustment_sets_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  return [`list()`](https://rdrr.io/r/base/list.html), where some of
  them errored and
  [`is_valid_adjustment_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  accepted a `Z` holding `Y` when `X` has no effect on `Y`.
  [`minimal_separator()`](https://caugi.org/dev/reference/minimal_separator.md)
  returns `NULL` when `X` and `Y` overlap or `I` contains a node of
  either; it returned a set that does not separate them.

- caugi’s JSON output now validates against its published schema: the
  schema allows the top-level `$schema` key that every file has, and its
  class list includes MPDAG, CPDAG and AG
  ([\#419](https://github.com/frederikfabriciusbjerre/caugi/issues/419)).

- Removed doc claims of support that does not exist:
  [`minimal_separator()`](https://caugi.org/dev/reference/minimal_separator.md)
  no longer lists CPDAG and RCG,
  [`write_caugi()`](https://caugi.org/dev/reference/write_caugi.md)/[`caugi_serialize()`](https://caugi.org/dev/reference/caugi_serialize.md)
  take a `caugi` object (not anything coercible to one), and the
  serialization vignette no longer lists circle edges as valid in a PDAG
  ([\#457](https://github.com/frederikfabriciusbjerre/caugi/issues/457)).

- Fixed wrong defaults in the docs: the
  [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) layout list
  now includes `"tiered"` and `"circle"`, `tier_style` documents that
  boxes and labels are shown by default, and
  [`generate_graph()`](https://caugi.org/dev/reference/generate_graph.md)
  documents `n >= 1`
  ([\#454](https://github.com/frederikfabriciusbjerre/caugi/issues/454)).

- Fixed doc examples whose stated output was wrong:
  [`is_cpdag()`](https://caugi.org/dev/reference/is_cpdag.md) (the
  triangle is not a CPDAG),
  [`aid()`](https://caugi.org/dev/reference/aid.md) and the
  [`minimal_separator()`](https://caugi.org/dev/reference/minimal_separator.md)
  ADMG example
  ([\#456](https://github.com/frederikfabriciusbjerre/caugi/issues/456)).

- The tiered layout and `plot(tiers = )` now error on nodes without a
  tier instead of silently putting them in tier 0. Unknown nodes, nodes
  in more than one tier, `NA` and non-whole tiers are checked the same
  way for every `tiers` format
  ([\#428](https://github.com/frederikfabriciusbjerre/caugi/issues/428)).

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) now matches
  the output of a custom layout function to the nodes by name, so a
  function that returns rows in a different order no longer mislabels
  the nodes (and reverses arrows). Its output gets the same checks as a
  precomputed layout
  ([\#427](https://github.com/frederikfabriciusbjerre/caugi/issues/427)).

- The Sugiyama layout, and so the default
  [`plot()`](https://caugi.org/dev/reference/plot.caugi.md), no longer
  panics on graphs with self-loops; self-loops are left out of the
  layering
  ([\#422](https://github.com/frederikfabriciusbjerre/caugi/issues/422)).

- The Kamada-Kawai layout now uses correct graph distances for symmetric
  edges (`---`, `<->`, `o-o`). Its distance search skipped symmetric
  edges from a higher- to a lower-index node, which distorted every
  layout of a UG, CPDAG or ADMG
  ([\#420](https://github.com/frederikfabriciusbjerre/caugi/issues/420)).

- [`register_caugi_edge()`](https://caugi.org/dev/reference/register_caugi_edge.md)
  now rejects glyphs that contain whitespace.
  [`read_graphml()`](https://caugi.org/dev/reference/read_graphml.md)
  trims `<data>` text, so a glyph such as `" ~ "` could be registered
  and written but not read back
  ([\#416](https://github.com/frederikfabriciusbjerre/caugi/issues/416)).

- [`read_graphml()`](https://caugi.org/dev/reference/read_graphml.md)
  now reads edges without an `edge_type` as `---` when the graph
  declares `edgedefault="undirected"`, as documented, instead of always
  as `-->`
  ([\#415](https://github.com/frederikfabriciusbjerre/caugi/issues/415)).

- [`read_graphml()`](https://caugi.org/dev/reference/read_graphml.md)
  now reads self-closing `<edge .../>` elements, the usual way other
  tools write edges without data, instead of silently dropping them
  ([\#414](https://github.com/frederikfabriciusbjerre/caugi/issues/414)).

- [`simulate_data()`](https://caugi.org/dev/reference/simulate_data.md)
  now errors when a custom equation references a graph node that is not
  a parent of the node, instead of silently reading a variable of that
  name from the calling environment
  ([\#403](https://github.com/frederikfabriciusbjerre/caugi/issues/403)).

- [`simulate_data()`](https://caugi.org/dev/reference/simulate_data.md)
  now keeps non-syntactic node names such as `"my var"` in the output
  instead of failing with “undefined columns selected”
  ([\#402](https://github.com/frederikfabriciusbjerre/caugi/issues/402)).

- [`exogenous()`](https://caugi.org/dev/reference/exogenous.md) on a UG
  now honours `undirected_as_parents`: by default undirected edges are
  ignored, so every node is exogenous, as for PDAGs. Query `index`
  arguments now reject `NaN` and non-whole values instead of silently
  using node 1, and out-of-range errors report the 1-based index
  ([\#386](https://github.com/frederikfabriciusbjerre/caugi/issues/386)).

- [`markov_blanket()`](https://caugi.org/dev/reference/markov_blanket.md)
  on ADMGs and AGs now returns every node joined by a collider path.
  ADMGs missed children and AGs missed the districts of children, so the
  same graph had a different blanket depending on its class. DAGs, ADMGs
  and AGs now share one implementation
  ([\#384](https://github.com/frederikfabriciusbjerre/caugi/issues/384)).

- [`anteriors()`](https://caugi.org/dev/reference/anteriors.md) and
  [`posteriors()`](https://caugi.org/dev/reference/posteriors.md) now
  work on ADMGs (where they equal ancestors and descendants) and UGs
  (the connected component), and
  [`ancestors()`](https://caugi.org/dev/reference/ancestors.md)/[`descendants()`](https://caugi.org/dev/reference/descendants.md)
  return nothing on a UG instead of erroring. On UNKNOWN graphs all four
  follow directed and undirected edges by edge class, so custom registry
  edges work, and only error on partially directed edges.
  [`m_separated()`](https://caugi.org/dev/reference/m_separated.md) now
  also accepts UGs (plain graph separation). Together these let
  [`condition_marginalize()`](https://caugi.org/dev/reference/condition_marginalize.md)
  run on ADMG and UG input; DAG input keeps using d-separation
  ([\#383](https://github.com/frederikfabriciusbjerre/caugi/issues/383)).

- [`subgraph()`](https://caugi.org/dev/reference/subgraph.md) now
  re-checks the class of a CPDAG or MPDAG and downgrades it to the
  strongest class the subgraph still satisfies, instead of copying the
  label and failing on every later query
  ([\#382](https://github.com/frederikfabriciusbjerre/caugi/issues/382)).

- [`count_dags()`](https://caugi.org/dev/reference/count_dags.md) and
  [`enumerate_dags()`](https://caugi.org/dev/reference/enumerate_dags.md)
  now return 0 and an empty list for PDAGs with no consistent DAG
  extension, instead of DAGs with new v-structures
  ([\#381](https://github.com/frederikfabriciusbjerre/caugi/issues/381)).

- [`is_mpdag()`](https://caugi.org/dev/reference/is_mpdag.md),
  [`is_cpdag()`](https://caugi.org/dev/reference/is_cpdag.md),
  `class = "MPDAG"`/`"CPDAG"` and AUTO no longer accept PDAGs with no
  consistent DAG extension, such as `G --> K --- X <-- Z`.
  [`is_mpdag()`](https://caugi.org/dev/reference/is_mpdag.md) and
  `class = "MPDAG"` also reject an undirected chordless 4-cycle, and
  AUTO labels a mixed graph containing one `"PDAG"` rather than
  `"MPDAG"`.
  [`meek_closure()`](https://caugi.org/dev/reference/meek_closure.md)
  now errors on such PDAGs instead of returning a graph with a new
  v-structure
  ([\#380](https://github.com/frederikfabriciusbjerre/caugi/issues/380)).

- [`meek_closure()`](https://caugi.org/dev/reference/meek_closure.md)
  now applies Meek’s rule R4, and
  [`is_mpdag()`](https://caugi.org/dev/reference/is_mpdag.md),
  `class = "MPDAG"` and AUTO no longer accept graphs where R4 still
  orients an edge. The rule labelled R4 before was a different (sound)
  rule that orients along an existing directed path; it is kept
  ([\#379](https://github.com/frederikfabriciusbjerre/caugi/issues/379)).

- [`is_cpdag()`](https://caugi.org/dev/reference/is_cpdag.md) and
  `class = "CPDAG"` no longer accept undirected components that are not
  chordal. The perfect-elimination check pivoted on the farthest instead
  of the nearest later neighbour
  ([\#378](https://github.com/frederikfabriciusbjerre/caugi/issues/378)).

- Passing an empty character vector to Rust no longer aborts the R
  session, e.g. `subgraph(cg, character(0))` or
  `caugi_serialize(cg, tags = character(0))`
  ([\#396](https://github.com/frederikfabriciusbjerre/caugi/issues/396)).

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) now uses a
  common coordinate range for both axes, so floating-point noise in
  nearly horizontal or vertical layouts is no longer stretched to fill
  the panel
  ([\#424](https://github.com/frederikfabriciusbjerre/caugi/issues/424)).

- [`to_dot()`](https://caugi.org/dev/reference/to_dot.md) now quotes
  node names that are DOT keywords (`node`, `edge`, `graph`, `digraph`,
  `subgraph`, `strict`, in any case), and escapes `"` and `\\` in string
  attribute values.

- `caugi(..., nodes = )` no longer drops isolated nodes declared in the
  DSL, e.g. `D` in `caugi(A %-->% B, D, nodes = c("A", "B", "C"))`.

- [`as_adjacency()`](https://caugi.org/dev/reference/as_adjacency.md)
  now errors on `<->` edges, as documented, instead of encoding them the
  same as `---`.

- `as_caugi(<igraph>, collapse = TRUE)` no longer drops a mutual pair
  when the reverse edge comes first (e.g. `B -> A` before `A -> B`).

- `--o` edges now round-trip through dagitty:
  [`as_caugi()`](https://caugi.org/dev/reference/as_caugi.md) reads
  dagitty’s `o--` code (written by
  [`as_dagitty()`](https://caugi.org/dev/reference/as_dagitty.md) for
  `--o`) instead of erroring.

- [`as_dagitty()`](https://caugi.org/dev/reference/as_dagitty.md) now
  quotes node names, so names with spaces or edge symbols
  (e.g. `"my var"`, `"x->y"`) no longer turn into extra nodes or edges.
  It errors on nodes named `node` or `graph`, which dagitty rejects.

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) now reads a
  numeric `tier_style` `padding` as mm, like node padding, instead of
  erroring. The docs now give the correct default (4 mm).

- Numeric node names in the DSL are no longer written in scientific
  notation: `100000 %-->% B` now creates node `"100000"` instead of
  `"1e+05"`.

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) now accepts
  a precomputed layout whose `name` column is a factor.

- [`condition_marginalize()`](https://caugi.org/dev/reference/condition_marginalize.md)
  now errors on unknown nodes in `cond_vars` or `marg_vars` instead of
  silently ignoring them.

- [`condition_marginalize()`](https://caugi.org/dev/reference/condition_marginalize.md)
  no longer errors when the resulting graph has no edges, e.g. for
  `X --> Z <-- Y` with `Z` marginalized.

- `generate_graph(seed = )` and `simulate_data(seed = )` no longer reset
  the global random number state; the caller’s state is restored on
  exit.

- [`generate_graph()`](https://caugi.org/dev/reference/generate_graph.md)
  no longer overflows an integer for `n >= 46342`.

- [`as_caugi()`](https://caugi.org/dev/reference/as_caugi.md) on an
  igraph with no vertices now gives a graph with no nodes instead of a
  single node `"V"`.

- [`as_caugi()`](https://caugi.org/dev/reference/as_caugi.md) on a
  matrix now errors when `rownames` and `colnames` are both set and
  differ, instead of silently using the `colnames`.

- [`write_caugi()`](https://caugi.org/dev/reference/write_caugi.md) and
  [`read_caugi()`](https://caugi.org/dev/reference/read_caugi.md) now
  expand `~` in `path`.

- [`caugi_layout_sugiyama()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md)
  now places parents above their children, matching the documented
  top-to-bottom flow. This also fixes automatic layouts and plots of
  DAGs, including graphs with disconnected components
  ([\#421](https://github.com/frederikfabriciusbjerre/caugi/issues/421)).

- [`is_valid_adjustment_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and
  [`all_adjustment_sets_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  no longer reject valid adjustment sets that contain a descendant of a
  treatment. The forbidden set counted every treatment that is an
  ancestor of `Y` as a node on a causal path, so it forbade all of
  `De(X ∩ An(Y))` instead of only the descendants of the non-treatment
  nodes on *proper* causal paths (those whose only treatment node is the
  first). With one treatment, `{D}` was rejected for `X --> Y`,
  `X --> D`; with several, `{W}` was rejected for
  `X1 --> W --> X2 --> Y` with `X = c("X1", "X2")`. Both functions are
  now checked against a brute-force implementation of the criterion.

- [`adjustment_set()`](https://caugi.org/dev/reference/adjustment_set.md)
  now checks its result against the generalized adjustment criterion and
  errors when it is not valid, rather than returning an invalid set.
  This affected graphs where a node of `Y` is a parent of `X`, where no
  valid set exists, and `type = "optimal"` when `Y` is not a descendant
  of `X`: for `X <-- U --> Y` it returned the empty set, and now errors
  because the effect is zero, pointing to `type = "backdoor"`, which
  returns `U`.

### Deprecations

- The `force_check` argument of
  [`is_acyclic()`](https://caugi.org/dev/reference/is_acyclic.md),
  [`is_simple()`](https://caugi.org/dev/reference/is_simple.md),
  [`is_dag()`](https://caugi.org/dev/reference/is_dag.md),
  [`is_pdag()`](https://caugi.org/dev/reference/is_pdag.md),
  [`is_ug()`](https://caugi.org/dev/reference/is_ug.md),
  [`is_admg()`](https://caugi.org/dev/reference/is_admg.md),
  [`is_ag()`](https://caugi.org/dev/reference/is_ag.md) and
  [`is_mag()`](https://caugi.org/dev/reference/is_mag.md) is deprecated
  and will be removed in caugi 2.0.0. A graph’s class is validated when
  the graph is built, so there is nothing to force. Supplying it still
  works but warns.

- The `*_index` twin arguments of
  [`d_separated()`](https://caugi.org/dev/reference/d_separated.md),
  [`m_separated()`](https://caugi.org/dev/reference/m_separated.md),
  [`adjustment_set()`](https://caugi.org/dev/reference/adjustment_set.md),
  [`is_valid_backdoor()`](https://caugi.org/dev/reference/adjustment_deprecated.md),
  [`all_backdoor_sets()`](https://caugi.org/dev/reference/adjustment_deprecated.md),
  [`minimal_separator()`](https://caugi.org/dev/reference/minimal_separator.md),
  [`is_valid_adjustment_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md),
  [`all_adjustment_sets_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and
  [`is_visible_edge()`](https://caugi.org/dev/reference/is_visible_edge.md)
  (`X_index`, `Y_index`, `Z_index`, `I_index`, `R_index`, `from_index`,
  `to_index`) are deprecated and will be removed in caugi 2.0.0. Pass
  node names instead, e.g. `X = nodes(cg)$name[i]`. Supplying them still
  works but warns
  ([\#360](https://github.com/frederikfabriciusbjerre/caugi/issues/360)).

- The `use_open_graph_definition` option of
  [`caugi_options()`](https://caugi.org/dev/reference/caugi_options.md)
  is deprecated and will be removed in caugi 2.0.0. Pass the `open`
  argument to
  [`ancestors()`](https://caugi.org/dev/reference/ancestors.md),
  [`descendants()`](https://caugi.org/dev/reference/descendants.md),
  [`anteriors()`](https://caugi.org/dev/reference/anteriors.md) and
  [`posteriors()`](https://caugi.org/dev/reference/posteriors.md)
  instead. Setting it to `FALSE` still works but warns
  ([\#364](https://github.com/frederikfabriciusbjerre/caugi/issues/364)).

- The `x` argument of
  [`caugi_layout()`](https://caugi.org/dev/reference/caugi_layout.md) is
  deprecated and will be removed in caugi 2.0.0. Use `cg`, as every
  other function does. Supplying `x` still works but warns
  ([\#363](https://github.com/frederikfabriciusbjerre/caugi/issues/363)).

- [`caugi_layout_sugiyama()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md),
  [`caugi_layout_fruchterman_reingold()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md),
  [`caugi_layout_kamada_kawai()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md),
  [`caugi_layout_bipartite()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md),
  [`caugi_layout_tiered()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md)
  and
  [`caugi_layout_circle()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md)
  are deprecated and will be removed in caugi 2.0.0. Use
  [`caugi_layout()`](https://caugi.org/dev/reference/caugi_layout.md)
  with the matching `method` instead; it takes `partition`, `tiers` and
  `orientation` in `...`, now documented there. Calling them still works
  but warns
  ([\#367](https://github.com/frederikfabriciusbjerre/caugi/issues/367)).

- The `truth` and `guess` arguments of
  [`aid()`](https://caugi.org/dev/reference/aid.md) are deprecated and
  will be removed in caugi 2.0.0. Use `cg1` (the true graph) and `cg2`,
  as [`shd()`](https://caugi.org/dev/reference/shd.md),
  [`hd()`](https://caugi.org/dev/reference/hd.md) and
  [`markov_equivalent()`](https://caugi.org/dev/reference/markov_equivalent.md)
  do. Supplying them still works but warns
  ([\#362](https://github.com/frederikfabriciusbjerre/caugi/issues/362)).

- Passing equations in `...` to
  [`simulate_data()`](https://caugi.org/dev/reference/simulate_data.md)
  is deprecated and will be removed in caugi 2.0.0. Pass them as a named
  list of one-sided formulas in the new `equations` argument instead,
  e.g. `equations = list(B = ~ 0.5 * A + rnorm(n))`. This also works for
  nodes named like
  [`simulate_data()`](https://caugi.org/dev/reference/simulate_data.md)’s
  own arguments, such as `n`, `c` or `seed`. Passing them in `...` still
  works but warns
  ([\#369](https://github.com/frederikfabriciusbjerre/caugi/issues/369)).

- [`all_backdoor_sets()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and
  [`all_adjustment_sets_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  are deprecated and will be removed in caugi 2.0.0. Use
  `all_adjustment_sets(type = "backdoor")` and
  [`all_adjustment_sets()`](https://caugi.org/dev/reference/all_adjustment_sets.md)
  instead. Calling them still works but warns
  ([\#354](https://github.com/frederikfabriciusbjerre/caugi/issues/354)).

- [`is_valid_backdoor()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and
  [`is_valid_adjustment_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  are deprecated and will be removed in caugi 2.0.0. Use
  `is_valid_adjustment(type = "backdoor")` and
  [`is_valid_adjustment()`](https://caugi.org/dev/reference/is_valid_adjustment.md)
  instead. Calling them still works but warns
  ([\#355](https://github.com/frederikfabriciusbjerre/caugi/issues/355)).

- The `cond_vars` and `marg_vars` arguments of
  [`condition_marginalize()`](https://caugi.org/dev/reference/condition_marginalize.md)
  are deprecated and will be removed in caugi 2.0.0. Use `selection` and
  `latents`, as
  [`dag_to_pag()`](https://caugi.org/dev/reference/dag_to_pag.md) and
  [`latent_project()`](https://caugi.org/dev/reference/latent_project.md)
  do. Supplying them still works but warns
  ([\#361](https://github.com/frederikfabriciusbjerre/caugi/issues/361)).

## caugi 1.4.0

CRAN release: 2026-10-27

- Updates for compatibility with S7 \> 0.2.2.

### New Features

- Add [`components()`](https://caugi.org/dev/reference/components.md) to
  partition graphs into weakly connected components or strongly
  connected components of the directed part, including cyclic graphs of
  class `"UNKNOWN"`.

### Performance Improvements

- [`remove_edges()`](https://caugi.org/dev/reference/caugi_verbs.md) now
  removes edges directly in Rust, avoiding graph table reconstruction
  and redundant session cloning.
- Node and edge tables use faster constructors, reducing overhead when
  building graphs and retrieving
  [`nodes()`](https://caugi.org/dev/reference/nodes.md) and
  [`edges()`](https://caugi.org/dev/reference/edges.md).

### Improvements

- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) defaults
  arrowhead fill to the final edge `col`, while preserving explicit
  `fill` settings
  ([\#435](https://github.com/frederikfabriciusbjerre/caugi/issues/435)).

- [`is_simple()`](https://caugi.org/dev/reference/is_simple.md) now
  always checks the graph itself instead of returning the declared
  `simple` flag; `force_check` is ignored.

- [`remove_edges()`](https://caugi.org/dev/reference/caugi_verbs.md)
  without `edge` now only errors when the given pair actually holds
  several edges, instead of whenever the graph allows multi-edges.

### Bug Fixes

- `"ADMG"` graphs now reject self-loops; previously
  `caugi(A %<->% A, class = "ADMG", simple = FALSE)` was accepted.

- [`is_dag()`](https://caugi.org/dev/reference/is_dag.md),
  [`is_pdag()`](https://caugi.org/dev/reference/is_pdag.md),
  [`is_ug()`](https://caugi.org/dev/reference/is_ug.md),
  [`is_ag()`](https://caugi.org/dev/reference/is_ag.md),
  [`is_cpdag()`](https://caugi.org/dev/reference/is_cpdag.md),
  [`is_mpdag()`](https://caugi.org/dev/reference/is_mpdag.md) and
  [`is_mag()`](https://caugi.org/dev/reference/is_mag.md) now return
  `FALSE` for graphs with parallel edges or self-loops.

- [`mutate_caugi()`](https://caugi.org/dev/reference/mutate_caugi.md)
  now gives the converted graph the target class’s multi-edge rule, so
  e.g. a bow (`A %-->% B`, `A %<->% B`) converts to a valid ADMG instead
  of a simple graph with parallel edges that failed on
  [`build()`](https://caugi.org/dev/reference/build.md) or any query.
  The converted graph is now built eagerly, so invalid conversions fail
  immediately.

- [`m_separated()`](https://caugi.org/dev/reference/m_separated.md) now
  handles ADMG collider paths with multiple bidirected edges, such as
  `a -> b <-> c <-> d` given `{b, c}`. This also fixes
  [`is_valid_adjustment_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and
  [`all_adjustment_sets_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md),
  which use the same separation routine in the proper backdoor graph.

- [`dag_from_pdag()`](https://caugi.org/dev/reference/dag_from_pdag.md)
  no longer adds v-structures the input PDAG did not have. Dor and
  Tarsi’s condition (b) requires every undirected neighbour of the
  candidate sink to be adjacent to *all* its other neighbours; the
  previous implementation only required the undirected neighbours to be
  pairwise adjacent, so on e.g. `A --> B <-- C` with `B --- D` it
  oriented `D --> B` and created two v-structures. The algorithm now
  lives in Rust, like every other graph algorithm in the package.

- `==` and `!=` for `caugi` objects now compare a symmetric edge as an
  unordered pair, so `caugi(A %---% B) == caugi(B %---% A)` is `TRUE` as
  it should be. This affected `---`, `<->` and `o-o`, and any symmetric
  edge added with
  [`register_caugi_edge()`](https://caugi.org/dev/reference/register_caugi_edge.md);
  whether a glyph is symmetric is read from the graph’s own registry
  rather than hard-coded. Asymmetric glyphs remain direction-sensitive.
  testthat’s `expect_equal()` now agrees with `==`.

- Graphs now keep the edge definitions they were built with after
  [`reset_caugi_registry()`](https://caugi.org/dev/reference/registry.md)
  and re-registration. Previously `==`,
  [`add_edges()`](https://caugi.org/dev/reference/caugi_verbs.md),
  [`mutate_caugi()`](https://caugi.org/dev/reference/mutate_caugi.md)
  and other verbs,
  [`write_caugi()`](https://caugi.org/dev/reference/write_caugi.md),
  [`caugi_serialize()`](https://caugi.org/dev/reference/caugi_serialize.md)
  and [`to_graphml()`](https://caugi.org/dev/reference/to_graphml.md)
  used the current global registry instead, so they could compare edges
  wrongly, fail with `Invalid edge code`, or write the wrong glyphs.
  Adding an edge type the graph was not built with is now an error.

### Deprecations

- The `simple` argument of
  [`caugi()`](https://caugi.org/dev/reference/caugi.md) and
  [`as_caugi()`](https://caugi.org/dev/reference/as_caugi.md), and the
  `@simple` property, are deprecated and will be removed in caugi 2.0.0.
  The graph class now determines whether multiple edges are allowed:
  when `simple` is omitted it is `FALSE` for `"UNKNOWN"` and `"ADMG"`
  and `TRUE` for every other class. Bows (`A %-->% B`, `A %<->% B`)
  therefore build as an ADMG, and parallel edges or self-loops build as
  `"UNKNOWN"`, without `simple = FALSE`. With the default
  `class = "AUTO"`, such graphs now resolve to `"ADMG"` (if valid) or
  `"UNKNOWN"` instead of erroring, and a graph that resolves to a simple
  class gets that class’s rule. Supplying `simple` still works but
  warns.

## caugi 1.3.0

CRAN release: 2026-09-09

### New Features

- Add
  [`enumerate_dags()`](https://caugi.org/dev/reference/enumerate_dags.md)
  to enumerate every DAG in the Markov equivalence class of a PDAG, and
  [`count_dags()`](https://caugi.org/dev/reference/count_dags.md) to
  return the MEC size without materializing every DAG
  ([\#297](https://github.com/frederikfabriciusbjerre/caugi/issues/297)).
- [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) now
  automatically bends edges around non-incident nodes that they would
  otherwise pass straight through, so edges between collinear nodes
  (e.g. within a tier) and edges crossing unrelated nodes stay visible.
  This is controlled by `edge_style$route` (default `TRUE`); disable it
  with `edge_style = list(route = FALSE)`, or per edge type/edge via the
  usual `edge_style` overrides.
- Add `==` and `!=` methods for `caugi` objects so `cg1 == cg2` returns
  a single logical comparing graph content (class, nodes, edges,
  `simple`) rather than session identity.
- Add first-class `"CPDAG"` graph class support across the constructor
  ([`caugi()`](https://caugi.org/dev/reference/caugi.md)), coercion
  ([`as_caugi()`](https://caugi.org/dev/reference/as_caugi.md)), and
  class mutation
  ([`mutate_caugi()`](https://caugi.org/dev/reference/mutate_caugi.md)).
  Construction validates the full CPDAG invariant (chordal chain
  components, an acyclic component DAG, Meek closure, and strong arrow
  protection). `generate_graph(class = "CPDAG")` now returns a graph
  with `@graph_class = "CPDAG"` instead of `"MPDAG"`, the precise label
  for the essential graph of a Markov equivalence class. Predicates
  defined on PDAGs and MPDAGs
  ([`is_pdag()`](https://caugi.org/dev/reference/is_pdag.md),
  [`is_mpdag()`](https://caugi.org/dev/reference/is_mpdag.md), etc.)
  continue to accept CPDAGs unchanged.
- Meek-closed PDAGs are now reported with `@graph_class = "MPDAG"`
  instead of `"PDAG"`. This affects the result of
  [`meek_closure()`](https://caugi.org/dev/reference/meek_closure.md)
  and `generate_graph(class = "CPDAG")`. Predicates and verbs defined on
  PDAGs ([`is_pdag()`](https://caugi.org/dev/reference/is_pdag.md),
  [`mutate_caugi()`](https://caugi.org/dev/reference/mutate_caugi.md),
  etc.) continue to accept MPDAGs unchanged.

### Improvements

- [`aid()`](https://caugi.org/dev/reference/aid.md) is now implemented
  natively in caugi’s Rust backend, removing the external `gadjid`
  dependency (and its pinned git revision and vendored sources). Results
  are unchanged. The AID implementation (`src/rust/src/graph/aid.rs`) is
  a derivative of `gadjid` and is licensed MPL-2.0; the rest of the
  crate remains MIT. [`aid()`](https://caugi.org/dev/reference/aid.md)
  now takes inputs of class `"DAG"` or `"CPDAG"` (previously `"DAG"` or
  `"PDAG"`).
- Licensing of bundled code is now declared for CRAN: a top-level
  `LICENSE.note` documents the MPL-2.0 component (the AID files derived
  from `gadjid`) and the licenses of the vendored Rust crates, and their
  copyright holders are recorded via `cph`/`ctb` roles in `Authors@R`.
- `adjustment_set(type = "backdoor")` now returns an inclusion-minimal
  backdoor adjustment set, computed in linear time as a minimal
  d-separator in the proper backdoor graph, rather than the full set of
  parents of the exposure.
- The performance vignette is now a true vignette (rather than a
  pkgdown-only article) and is rebuilt manually from a cross-language
  harness under `tools/benchmark/`. The harness compares `caugi` to
  `igraph`, `bnlearn`, `dagitty`, `ggm`, `pcalg`, `pgmpy`, and Tetrad on
  a `n ∈ {100, 1000, 10000}` grid. The d-separation benchmark now uses a
  minimal d-separator computed via
  [`minimal_separator()`](https://caugi.org/dev/reference/minimal_separator.md)
  (previously used a backdoor adjustment set, which is not in general a
  d-separating set).

### Bug Fixes

- Fix [`hd()`](https://caugi.org/dev/reference/hd.md) returning results
  that depended on the order in which nodes were declared. The Hamming
  distance now aligns nodes by name before comparing, so logically
  identical graphs always give the same distance
  ([\#323](https://github.com/frederikfabriciusbjerre/caugi/issues/323)).
- Fix
  [`dag_from_pdag()`](https://caugi.org/dev/reference/dag_from_pdag.md)
  failing with `` `from`, `edge`, `to` must be equal length. `` when a
  sink had multiple undirected neighbors
  ([\#298](https://github.com/frederikfabriciusbjerre/caugi/issues/298)).
- Fixed a bug causing a partially undirected (`--o`) edges to be plotted
  as undirected edges.
- Fix `adjustment_set(type = "backdoor")` returning an invalid (often
  empty) set when a parent of the exposure lies on a backdoor path but
  is not an ancestor of the outcome
  ([\#308](https://github.com/frederikfabriciusbjerre/caugi/issues/308)).
  The result is now always a valid backdoor adjustment set.
- Fixed [`is_mag()`](https://caugi.org/dev/reference/is_mag.md)
  returning incorrect results for some ancestral graphs
  ([\#309](https://github.com/frederikfabriciusbjerre/caugi/issues/309)).
  Adjacency was tested by binary-searching the concatenation of
  separately sorted neighbor buckets, which is not globally sorted, so
  some adjacent pairs were missed.
- Stripped non-build files (`tests/`, `examples/`, trybuild fixtures)
  from the vendored Rust dependencies so no vendored path exceeds 100
  characters. This silences pak’s “very long paths” warning and avoids
  installation failures on Windows without long-path support
  ([\#319](https://github.com/frederikfabriciusbjerre/caugi/issues/319)).
- Fixed [`to_dot()`](https://caugi.org/dev/reference/to_dot.md) and
  [`to_mermaid()`](https://caugi.org/dev/reference/to_mermaid.md) (and
  [`write_dot()`](https://caugi.org/dev/reference/write_dot.md)/[`write_mermaid()`](https://caugi.org/dev/reference/write_mermaid.md))
  silently converting partial `--o` and `o-o` edges into plain directed
  edges, dropping the circle endpoints
  ([\#307](https://github.com/frederikfabriciusbjerre/caugi/issues/307)).

### Deprecations

- The first argument of
  [`dag_from_pdag()`](https://caugi.org/dev/reference/dag_from_pdag.md)
  is now named `cg`, matching the convention used by the rest of the
  package. The previous name `PDAG` continues to work as an alias but
  emits a deprecation warning.

## caugi 1.2.0

CRAN release: 2026-05-05

### New Features

- Add
  [`caugi_layout_circle()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md)
  and a `"circle"` method for
  [`caugi_layout()`](https://caugi.org/dev/reference/caugi_layout.md)
  that places nodes evenly along the perimeter of a circle
  ([\#108](https://github.com/frederikfabriciusbjerre/caugi/issues/108)).
- Add
  [`list_caugi_edges()`](https://caugi.org/dev/reference/registry.md)
  function to list all available edge types.
- Add first-class `"MPDAG"` graph class support across constructor,
  class mutation, and class resolution. `class = "AUTO"` now resolves
  Meek-closed PDAGs to `"MPDAG"`.

### Improvements

- Improved performance of all queries. Speedups are more significant on
  larger graphs, but even on small graphs, queries are roughly 5x
  faster.
- [`exogenize()`](https://caugi.org/dev/reference/exogenize.md) is now
  implemented in Rust for DAGs, which reduces overhead on larger graphs.
- [`normalize_latent_structure()`](https://caugi.org/dev/reference/normalize_latent_structure.md)
  is now implemented in Rust for DAGs for faster latent normalization
  workflows.
- [`minimal_d_separator()`](https://caugi.org/dev/reference/minimal_separator.md)
  is renamed to
  [`minimal_separator()`](https://caugi.org/dev/reference/minimal_separator.md)
  and now supports ADMG and AG inputs (previously DAG-only), returning a
  minimal m-separator. Implemented via the unified linear-time algorithm
  of van der Zander & Liśkiewicz (UAI 2020). The old name
  [`minimal_d_separator()`](https://caugi.org/dev/reference/minimal_separator.md)
  remains as a deprecated alias.

### Bug Fixes

- Fix [`m_separated()`](https://caugi.org/dev/reference/m_separated.md)
  on ADMGs: moralization now marries every pair in `pa(v) ∪ sp(v)`, not
  just `pa(v)`. The old code missed moral edges from bidirected
  co-parents and gave false positives (e.g. claimed `Z ⊥ Y | X` for
  `Z -> X -> Y`, `X <-> Y`).
- Fix
  [`is_valid_adjustment_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and
  [`all_adjustment_sets_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  to verify the GAC’s m-separation condition in the proper backdoor
  graph rather than via a per-neighbour decomposition. The old check
  trivially accepted neighbours of `X` that were themselves in `Z`, so
  it falsely classified `{C}` as a valid adjustment set in the M-bias
  ADMG `C -> X, C <-> X, C -> Y, C <-> Y, X -> Y`
  ([\#277](https://github.com/frederikfabriciusbjerre/caugi/issues/277)).

## caugi 1.1.0

CRAN release: 2026-03-20

### New Features

- Add
  [`normalize_latent_structure()`](https://caugi.org/dev/reference/normalize_latent_structure.md),
  which normalizes the latent structure of a DAG while preserving the
  marginal model over observed variables.
- Add
  [`minimal_d_separator()`](https://caugi.org/dev/reference/minimal_separator.md),
  which computes a minimal d-separator between sets of nodes in a DAG,
  with support for mandatory inclusions and restrictions.
- Add [`posteriors()`](https://caugi.org/dev/reference/posteriors.md)
  query function, which is the dual of
  [`anteriors()`](https://caugi.org/dev/reference/anteriors.md). It
  returns all nodes reachable by following paths where every edge is
  either undirected or directed away from the source node. For DAGs,
  [`posteriors()`](https://caugi.org/dev/reference/posteriors.md) equals
  [`descendants()`](https://caugi.org/dev/reference/descendants.md). For
  PDAGs and AGs, it includes both descendants and nodes reachable via
  undirected edges.
- You can now specify whether to use an open or closed graph definition
  for the queries
  [`ancestors()`](https://caugi.org/dev/reference/ancestors.md),
  [`anteriors()`](https://caugi.org/dev/reference/anteriors.md),
  [`descendants()`](https://caugi.org/dev/reference/descendants.md), and
  [`posteriors()`](https://caugi.org/dev/reference/posteriors.md). This
  can be set globally with
  [`caugi_options()`](https://caugi.org/dev/reference/caugi_options.md)
  or locally with the `open = TRUE/FALSE` argument. The default remains
  `open = TRUE`.
- Add [`is_mpdag()`](https://caugi.org/dev/reference/is_mpdag.md) query
  to check whether a PDAG is closed under Meek’s orientation rules
  (R1-R4), and
  [`meek_closure()`](https://caugi.org/dev/reference/meek_closure.md) to
  orient all implied edges until Meek closure.

### Improvements

- [`caugi_options()`](https://caugi.org/dev/reference/caugi_options.md)
  now supports nested key drilling: multiple unnamed arguments traverse
  nested options (e.g., `caugi_options("plot", "tier_style", "fill")`).
- Rust remains the single source of truth for graph state. Graph
  properties (`simple`, `graph_class`, `nodes`, `edges`) are sourced
  from the `session`.
  - A session is always created, including empty graphs (n = 0), which
    simplifies property access.
  - Deprecated compatibility properties `@.state`, `@name_index_map`,
    `@built`, and `@ptr` now warn on access and return `NULL`.
  - Deprecated compatibility constructor arguments `build` and `state`
    in [`caugi()`](https://caugi.org/dev/reference/caugi.md) now warn
    and are ignored.
- The `inplace` parameter in verb functions
  ([`add_edges()`](https://caugi.org/dev/reference/caugi_verbs.md),
  [`remove_edges()`](https://caugi.org/dev/reference/caugi_verbs.md),
  [`set_edges()`](https://caugi.org/dev/reference/caugi_verbs.md),
  [`add_nodes()`](https://caugi.org/dev/reference/caugi_verbs.md),
  [`remove_nodes()`](https://caugi.org/dev/reference/caugi_verbs.md)).
  All graph modifications now use copy-on-write semantics for
  consistency with R conventions. The parameter is deprecated and
  ignored with a warning.
- Added `all.equal` and `compare_proxy` methods for caugi objects to
  support graph-content comparison in tests.
- Add `asp` parameter to
  [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) for
  controlling the aspect ratio. When `asp = 1`, the plot respects equal
  units on both axes, preserving the layout coordinates. Works like base
  R’s `asp` parameter (y/x aspect ratio)
  ([\#195](https://github.com/frederikfabriciusbjerre/caugi/issues/195)).
- Add `pdag_to_dag()` function that generates a random DAG consistent
  with a given CPDAG/PDAG structure if possible
  ([\#201](https://github.com/frederikfabriciusbjerre/caugi/issues/201)).

### Bug Fixes

- Fixed a bug causing
  [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) to use
  incorrect layout if node names were not in the same order as in the
  graph object
  ([\#198](https://github.com/frederikfabriciusbjerre/caugi/issues/198)).
- Fixed [`set_edges()`](https://caugi.org/dev/reference/caugi_verbs.md)
  so that it correctly replaces symmetric edges in simple graphs.

### Deprecations

- The parameter `all` in
  [`districts()`](https://caugi.org/dev/reference/districts.md) has been
  deprecated. Use
  [`districts()`](https://caugi.org/dev/reference/districts.md) without
  arguments to get all districts.

## caugi 1.0.0

CRAN release: 2026-01-22

### New Features

- Add support for Ancestral Graphs (AGs), which combine directed
  (`-->`), bidirected (`<->`), and undirected (`---`) edges while
  satisfying ancestral graph constraints. New functions:
  [`is_ag()`](https://caugi.org/dev/reference/is_ag.md),
  [`is_mag()`](https://caugi.org/dev/reference/is_mag.md).
- Add `mode` argument to
  [`neighbors()`](https://caugi.org/dev/reference/neighbors.md)/[`neighbours()`](https://caugi.org/dev/reference/neighbors.md)
  to filter neighbors by edge direction or type (`"all"`, `"in"`,
  `"out"`, `"undirected"`, `"bidirected"`, `"partial"`). This is a
  structural query, and not a semantic query!
- [`neighbors()`](https://caugi.org/dev/reference/neighbors.md) now
  supports `class = "UNKNOWN"` graphs, including `mode`-based filtering.
- Add
  [`simulate_data()`](https://caugi.org/dev/reference/simulate_data.md)
  that enables simulation from DAGs using SEMs. Standard linear Gaussian
  SEMs are defaults, but more importantly custom SEMs are available.
- Add `"AUTO"` parameter for `class` in `caugi` objects. This
  automatically picks the graph class in order `DAG`, `UG`, `PDAG`,
  `ADMG`, `AG`.
- Add Ancestral Graphs (AG) with support for directed, bidirected, and
  undirected edges, plus new queries
  [`is_ag()`](https://caugi.org/dev/reference/is_ag.md) and
  [`is_mag()`](https://caugi.org/dev/reference/is_mag.md) and
  m-separation for AGs.
- Add [`exogenize()`](https://caugi.org/dev/reference/exogenize.md)
  function that exogenizes variables for any graph type. Current
  implementation is written in R, but it is so simple that it might be
  preferable over a Rust implementation. This might be changed later.
- Add
  [`latent_project()`](https://caugi.org/dev/reference/latent_project.md)
  function that does latent projection from DAGs to ADMGs.
- Add native caugi serialization format for saving and loading graphs.
  New functions:
  [`write_caugi()`](https://caugi.org/dev/reference/write_caugi.md),
  [`read_caugi()`](https://caugi.org/dev/reference/read_caugi.md),
  [`caugi_serialize()`](https://caugi.org/dev/reference/caugi_serialize.md),
  and
  [`caugi_deserialize()`](https://caugi.org/dev/reference/caugi_deserialize.md).
  The format is a versioned JSON schema that captures graph structure,
  class, and optional metadata (comments and tags).
- Add [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) method
  for visualizing graphs using various layout algorithms. The plot is
  rendered using grid graphics and returns a `caugi_plot` object that
  can be customized with `node_style`, `edge_style`, and `label_style`
  arguments. The
  [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) method
  accepts layouts as strings, functions, or pre-computed data.frames.
- Add
  [`caugi_layout()`](https://caugi.org/dev/reference/caugi_layout.md)
  function to compute node coordinates for graph visualization.
- Add dedicated layout functions:
  [`caugi_layout_sugiyama()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md),
  [`caugi_layout_fruchterman_reingold()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md),
  [`caugi_layout_kamada_kawai()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md),
  [`caugi_layout_bipartite()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md),
  and
  [`caugi_layout_tiered()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md).
  Each function provides an API for its specific algorithm.
- Add [`to_dot()`](https://caugi.org/dev/reference/to_dot.md) and
  [`write_dot()`](https://caugi.org/dev/reference/write_dot.md)
  functions for exporting caugi graphs to DOT (graphviz) format. The
  resulting object is a new S7 class, `caugi_export`, which has a
  `knit_print()` method for rendering DOT graphs in R Markdown and
  Quarto documents.
- Add GraphML and Mermaid import/export support: `to_graphml`,
  `write_graphml`, `read_graphml`, `to_mermaid`, `write_mermaid`, and
  `read_mermaid`
- Add plot composition operators for creating multi-plot layouts: `+`
  and `|` for horizontal arrangement, `/` for vertical stacking.
  Compositions can be nested arbitrarily (e.g., `(p1 + p2) / p3`).
- Add
  [`caugi_options()`](https://caugi.org/dev/reference/caugi_options.md)
  function for setting global defaults for plot appearance, including
  composition spacing and default styles for nodes, edges, labels, and
  titles.
- Add
  [`caugi_default_options()`](https://caugi.org/dev/reference/caugi_default_options.md)
  function to query or reset to package default options.
- Add a new vignette, “Graph Visualization with caugi”, demonstrating
  the new plotting capabilities and customization options.

### Improvements

- Add favicons for the package website.
- Standardize
  [`is_caugi()`](https://caugi.org/dev/reference/is_caugi.md) validation
  calls internally.
- Adopt [air](https://github.com/posit-dev/air) as the R code formatter
  for the package.
- [`caugi_layout_tiered()`](https://caugi.org/dev/reference/caugi_layout_deprecated.md)
  now returns a `tier` column and `orientation` attribute in the layout
  data.frame, allowing
  [`plot()`](https://caugi.org/dev/reference/plot.caugi.md) to
  automatically use tier information without requiring the `tiers`
  argument to be passed again.

### Bug Fixes

- Fix typo in error messages and documentation examples.
- Remove unused `index_name_map` parameter from internal `.cg_state()`
  function.
- Fix interpretation of directed edge endpoint positions in the Rust
  backend, improving correctness of direction-dependent
  algorithms/metrics (e.g. topological sorting and structural Hamming
  distance computations).
- Fix bug in `is_cpdag` function that returns `TRUE` on non-complete
  PDAGs.
- Fix bug in `shd` returning positive values for equivalent graphs given
  in shuffled order.

## caugi 0.4.0

- Add support for Acyclic Directed Mixed Graphs (ADMGs), which combine
  directed edges representing causal relationships with bidirected edges
  representing latent confounding.
- Add new functions for querying ADMGs:
  [`is_admg()`](https://caugi.org/dev/reference/is_admg.md),
  [`spouses()`](https://caugi.org/dev/reference/spouses.md),
  [`districts()`](https://caugi.org/dev/reference/districts.md), and
  [`m_separated()`](https://caugi.org/dev/reference/m_separated.md)
  (generalization of d-separation for graphs with bidirected edges).
- Add functions for adjustment set validation in ADMGs:
  [`is_valid_adjustment_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  and
  [`all_adjustment_sets_admg()`](https://caugi.org/dev/reference/adjustment_deprecated.md)
  implementing the Generalized Adjustment Criterion.
- Add
  [`mutate_caugi()`](https://caugi.org/dev/reference/mutate_caugi.md)
  function that allows conversion from one graph type to another.
- Add custom printing method for `caugi` objects.
- Add optional `edges_df` argument to
  [`caugi()`](https://caugi.org/dev/reference/caugi.md) for easier
  construction from existing data frames containing the columns `from`,
  `edge`, and `to`.
- Improve error handling across all graph types (DAG, PDAG, UG, ADMG)
  with more descriptive error messages.
- Update
  [`as_adjacency()`](https://caugi.org/dev/reference/as_adjacency.md)
  and [`as_igraph()`](https://caugi.org/dev/reference/as_igraph.md) to
  support bidirected edges.
- Update [`as_caugi()`](https://caugi.org/dev/reference/as_caugi.md)
  documentation to include “ADMG” as a valid class type for conversion.

## caugi 0.3.2

- Change website to `caugi.org/`.
- Minor modifications to `CONTRIBUTING.md`.
- Minor `README` rewrite.

## caugi 0.3.1

CRAN release: 2025-12-04

- Remove the use of `lockBinding` and `unlockBinding` in the package to
  silence R CMD check notes.

## caugi 0.3.0

- Add `mutate_caugi` function that allows conversion from one graph type
  to another.
- Add custom printing method.
- Add optional `edges_df` argument to `caugi` for easier construction
  from existing data frames containing the columns `from`, `edge`, and
  `to`.
- Update *How to use `caugi` in a package* vignette to use new
  conversion functionality.
- Add `CONTRIBUTING.md` to github.

## caugi 0.2.1

- Update function documentation to make package CRAN ready.
- Update performance vignette and change it to article.
- Add Michael Sachs and Johan Larsson to Authors in DESCRIPTION.
- Patch S4 class reading for `as_caugi`.

## caugi 0.2.0

- Drop dependencies on `dplyr` and `tibble`.
- Improve performance by letting all data wrangling be done by
  `data.table`.
- Edges and nodes are now `data.tables`.

## caugi 0.1.0

- Add Undirected Graphs (UG) to `caugi`.
- Refactor Rust backend for DAGs.
- Add NEWS.md!
