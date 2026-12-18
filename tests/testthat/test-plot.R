test_that("caugi_layout works with simple DAG", {
  cg <- caugi(
    A %-->% B + C,
    B %-->% D,
    C %-->% D,
    class = "DAG"
  )

  layout <- caugi_layout(cg)

  expect_s3_class(layout, "data.frame")
  expect_equal(nrow(layout), 4L)
  expect_named(layout, c("name", "x", "y"))
  expect_equal(layout$name, c("A", "B", "C", "D"))
  expect_type(layout$x, "double")
  expect_type(layout$y, "double")
})

test_that("caugi_layout works with single node", {
  cg <- caugi(A, class = "DAG")

  layout <- caugi_layout(cg)

  expect_s3_class(layout, "data.frame")
  expect_equal(nrow(layout), 1L)
  expect_equal(layout$name, "A")
})

test_that("plot.caugi uses the default node fill and arrow length", {
  cg <- caugi(
    A %-->% B + C,
    B %-->% D,
    class = "DAG"
  )

  # Open a null graphics device to avoid opening windows during tests
  pdf(NULL)
  on.exit(dev.off())

  p <- plot(cg)
  expect_s7_class(p, caugi_plot)

  node <- grid::getGrob(p@grob, "node.1")
  edge <- grid::getGrob(p@grob, "edge.1")
  expect_equal(node$gp$fill, "white")
  expect_equal(edge$arrow$length, grid::unit(2, "mm"))
})

test_that("plot.caugi accepts node_style arguments", {
  cg <- caugi(A %-->% B)

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(
    plot(
      cg,
      node_style = list(fill = "lightgreen", padding = 0.8)
    ),
    caugi_plot
  )
})

test_that("plot.caugi sizes nodes using the styled label width", {
  cg <- caugi(LongLabel)

  pdf(NULL, pointsize = 12)
  on.exit(dev.off())

  for (style in list(
    list(),
    list(fontsize = 24),
    list(fontface = "bold"),
    list(fontfamily = "mono"),
    list(cex = 1.5)
  )) {
    p <- plot(cg, label_style = style, node_style = list(padding = 2))
    node <- grid::getGrob(p@grob, "node.1")
    label <- grid::getGrob(p@grob, "label.1")
    diameter <- grid::convertWidth(2 * node$r, "mm", valueOnly = TRUE)
    width <- grid::convertWidth(grid::grobWidth(label), "mm", valueOnly = TRUE)
    expect_equal(diameter, width + 4)
  }
})

test_that("plot.caugi accepts local node_style arguments", {
  cg <- caugi(A %-->% B + C)

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(
    plot(
      cg,
      node_style = list(
        by_node = list(
          A = list(fill = "lightblue", col = "darkblue", lwd = 2),
          B = list(fill = "red")
        )
      )
    ),
    caugi_plot
  )
})

test_that("plot.caugi accepts edge_style arguments", {
  cg <- caugi(A %-->% B)

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(
    plot(
      cg,
      edge_style = list(col = "blue", arrow_size = 4)
    ),
    caugi_plot
  )
})

test_that("plot.caugi accepts local edge_style arguments", {
  cg <- caugi(A %-->% B + C)

  pdf(NULL)
  on.exit(dev.off())
  expect_s7_class(
    plot(
      cg,
      edge_style = list(
        by_edge = list(
          A = list(
            # Node-wide settings for A
            col = "red",
            lwd = 5
          )
        )
      )
    ),
    caugi_plot
  )

  expect_s7_class(
    plot(
      cg,
      edge_style = list(
        by_edge = list(
          A = list(
            # Node-wide settings for A
            col = "red",
            lwd = 5,
            B = list(
              # Specific edge overwrite A -> B
              col = "blue",
              lwd = 4
            )
          )
        )
      )
    ),
    caugi_plot
  )

  expect_s7_class(
    plot(
      cg,
      edge_style = list(
        by_edge = list(
          # Node-wide settings for A
          A = list(
            col = "red",
            lwd = 5
          ),
          # Specific edge overwrite also works for BA
          B = list(
            A = list(
              col = "blue",
              lwd = 4
            )
          )
        )
      )
    ),
    caugi_plot
  )
  expect_s7_class(
    plot(
      cg,
      edge_style = list(
        by_edge = list(
          # Node-wide settings for B, A -> C uses global settings
          B = list(
            col = "red",
            lwd = 5
          )
        )
      )
    ),
    caugi_plot
  )
})

test_that("plot.caugi works with single node", {
  cg <- caugi(A, class = "DAG")

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(plot(cg), caugi_plot)
})

test_that("plot.caugi builds graph if needed", {
  cg <- caugi(A %-->% B)

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(plot(cg), caugi_plot)
})

test_that("plot.caugi applies margins and title padding", {
  cg <- caugi(A %-->% B)

  pdf(NULL)
  on.exit(dev.off())

  p <- plot(cg, main = "Title")
  graph <- grid::getGrob(p@grob, "caugi.graph")
  layout <- graph$vp[[1]]$layout

  margin_widths <- grid::convertWidth(
    layout$widths[c(1, 3)],
    "mm",
    valueOnly = TRUE
  )
  expect_true(all(margin_widths > 0))
  expect_equal(margin_widths[1], margin_widths[2])

  top_bottom_margins <- grid::convertHeight(
    layout$heights[c(1, 5)],
    "mm",
    valueOnly = TRUE
  )
  expect_true(all(top_bottom_margins > 0))
  expect_equal(top_bottom_margins[1], top_bottom_margins[2])

  expect_gt(
    grid::convertHeight(layout$heights[[2]], "mm", valueOnly = TRUE),
    0
  )
  expect_gt(
    grid::convertHeight(layout$heights[[3]], "mm", valueOnly = TRUE),
    0
  )
})

test_that("automatic plots leave room for long labels at column width", {
  dag <- caugi(
    from = c("Age", "Age", "Activity", "Activity", "Fitness"),
    edge = rep("-->", 5),
    to = c(
      "Activity",
      "Blood pressure",
      "Blood pressure",
      "Fitness",
      "Blood pressure"
    ),
    class = "DAG"
  )
  chain <- caugi(
    from = c("Baseline health", "Physical activity"),
    edge = c("-->", "-->"),
    to = c("Physical activity", "Blood pressure"),
    class = "DAG"
  )

  pdf(NULL, width = 180 / 25.4, height = 106 / 25.4, pointsize = 7)
  on.exit(dev.off())

  clearance <- function(
    p,
    cg,
    scale = 0.5,
    expected_asp = NULL,
    fills_panel = FALSE
  ) {
    grid::grid.newpage()
    grid::pushViewport(grid::viewport(width = scale, height = scale))
    plot(p, newpage = FALSE)
    grid::grid.force()
    grid::seekViewport("caugi.vp")
    on.exit(grid::upViewport(0))

    if (!is.null(expected_asp)) {
      width <- grid::convertWidth(grid::unit(1, "native"), "mm", TRUE)
      height <- grid::convertHeight(grid::unit(1, "native"), "mm", TRUE)
      expect_equal(height / width, expected_asp)
    }

    positions <- vapply(
      seq_len(nrow(nodes(cg))),
      function(i) {
        node <- grid::grid.get(paste0("node.", i))
        c(
          grid::convertX(node$x, "mm", valueOnly = TRUE),
          grid::convertY(node$y, "mm", valueOnly = TRUE),
          grid::convertWidth(node$r, "mm", valueOnly = TRUE)
        )
      },
      numeric(3)
    )
    radii <- positions[3, ]
    if (fills_panel) {
      width <- grid::convertWidth(grid::unit(1, "npc"), "mm", TRUE)
      height <- grid::convertHeight(grid::unit(1, "npc"), "mm", TRUE)
      radius <- max(radii)
      expect_equal(
        range(positions[1, ] - radii, positions[1, ] + radii),
        c(-radius, width + radius)
      )
      expect_equal(
        range(positions[2, ] - radii, positions[2, ] + radii),
        c(-radius, height + radius)
      )
    }

    distances <- as.matrix(stats::dist(t(positions[1:2, ])))
    gaps <- distances - outer(radii, radii, "+")

    # The shifted circles and the edges must use the same centers.
    edge <- grid::grid.get("edge.1")
    endpoints <- match(
      c(edges(cg)$from[1], edges(cg)$to[1]),
      nodes(cg)$name
    )
    expect_equal(
      grid::convertX(grid::unit(c(edge$x0, edge$x1), "native"), "mm", TRUE),
      unname(positions[1, endpoints])
    )
    expect_equal(
      grid::convertY(grid::unit(c(edge$y0, edge$y1), "native"), "mm", TRUE),
      unname(positions[2, endpoints])
    )
    min(gaps[lower.tri(gaps)])
  }

  for (cg in list(dag, chain)) {
    automatic <- plot(cg)
    manual <- plot(cg, layout = caugi_layout(cg))
    expect_gt(clearance(automatic, cg, fills_panel = TRUE), 2.9)
    expect_lt(clearance(manual, cg), 0)
    expect_equal(
      clearance(automatic, cg, scale = 1),
      clearance(manual, cg, scale = 1)
    )
  }

  expect_gt(clearance(plot(dag, asp = 1), dag, expected_asp = 1), 0)
})

test_that("plot.caugi omits title spacing when main is NULL", {
  cg <- caugi(A %-->% B)

  pdf(NULL)
  on.exit(dev.off())

  p <- plot(cg)
  graph <- grid::getGrob(p@grob, "caugi.graph")
  layout <- graph$vp[[1]]$layout

  expect_equal(
    grid::convertHeight(layout$heights[[2]], "mm", valueOnly = TRUE),
    0
  )
  expect_equal(
    grid::convertHeight(layout$heights[[3]], "mm", valueOnly = TRUE),
    0
  )
})

test_that("caugi_layout works with fruchterman-reingold method", {
  cg <- caugi(
    A %-->% B + C,
    B %-->% D,
    C %-->% D,
    class = "DAG"
  )

  layout <- caugi_layout(cg, method = "fruchterman-reingold")

  expect_s3_class(layout, "data.frame")
  expect_equal(nrow(layout), 4L)
  expect_named(layout, c("name", "x", "y"))
  expect_equal(layout$name, c("A", "B", "C", "D"))
  expect_type(layout$x, "double")
  expect_type(layout$y, "double")
  expect_true(all(is.finite(layout$x)))
  expect_true(all(is.finite(layout$y)))
})

test_that("fruchterman-reingold layout works with mixed edge types", {
  cg <- caugi(
    A %-->% B,
    B %---% C,
    C %<->% D
  )

  layout <- caugi_layout(cg, method = "fruchterman-reingold")

  expect_s3_class(layout, "data.frame")
  expect_equal(nrow(layout), 4L)
  expect_true(all(is.finite(layout$x)))
  expect_true(all(is.finite(layout$y)))
})

test_that("sugiyama layout rejects mixed edge types", {
  cg <- caugi(
    A %-->% B,
    B %---% C
  )

  expect_error(caugi_layout(cg, method = "sugiyama"))
})

test_that("plot.caugi works with fruchterman-reingold layout", {
  cg <- caugi(
    A %-->% B + C,
    B %-->% D,
    class = "DAG"
  )

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(plot(cg, layout = "fruchterman-reingold"), caugi_plot)
})

test_that("auto method selects sugiyama for directed-only graphs", {
  cg <- caugi(
    A %-->% B %-->% C,
    class = "DAG"
  )

  layout_auto <- caugi_layout(cg, method = "auto")
  layout_sug <- caugi_layout(cg, method = "sugiyama")

  # Auto should produce same result as sugiyama for directed-only graphs
  expect_equal(layout_auto, layout_sug)
})

test_that("auto method selects fruchterman-reingold for mixed edge graphs", {
  cg <- caugi(
    A %-->% B,
    B %---% C
  )

  # Auto should work (selecting fruchterman-reingold internally)
  layout_auto <- caugi_layout(cg, method = "auto")
  expect_s3_class(layout_auto, "data.frame")
  expect_equal(nrow(layout_auto), 3L)

  # Sugiyama should fail
  expect_error(caugi_layout(cg, method = "sugiyama"))
})

test_that("plot with auto layout works", {
  # Test with directed-only
  cg_dir <- caugi(A %-->% B %-->% C, class = "DAG")

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(plot(cg_dir, layout = "auto"), caugi_plot)

  # Test with mixed edges
  cg_mixed <- caugi(A %-->% B, B %---% C)
  expect_s7_class(plot(cg_mixed, layout = "auto"), caugi_plot)
})

test_that("auto is the default method", {
  cg <- caugi(A %-->% B, class = "DAG")

  # Default should work without specifying method
  layout_default <- caugi_layout(cg)
  expect_s3_class(layout_default, "data.frame")

  pdf(NULL)
  on.exit(dev.off())

  # Default should work for plot too
  expect_s7_class(plot(cg), caugi_plot)
})

test_that("kamada-kawai layout works with simple DAG", {
  cg <- caugi(
    A %-->% B + C,
    B %-->% D,
    C %-->% D,
    class = "DAG"
  )

  layout <- caugi_layout(cg, method = "kamada-kawai")

  expect_s3_class(layout, "data.frame")
  expect_equal(nrow(layout), 4L)
  expect_named(layout, c("name", "x", "y"))
  expect_equal(layout$name, c("A", "B", "C", "D"))
  expect_type(layout$x, "double")
  expect_type(layout$y, "double")
  expect_true(all(is.finite(layout$x)))
  expect_true(all(is.finite(layout$y)))
})

test_that("kamada-kawai lays out a cycle the same for every edge type (#420)", {
  # A 6-cycle should come out as a regular hexagon: opposite nodes equally far.
  nm <- paste0("N", 0:5)
  for (ty in c("-->", "---", "<->", "o-o")) {
    cg <- caugi(
      from = nm,
      edge = rep(ty, 6),
      to = nm[c(2:6, 1)],
      nodes = nm,
      class = "UNKNOWN"
    )
    d <- as.matrix(stats::dist(caugi_layout(cg, "kamada-kawai")[, c("x", "y")]))
    opposite <- c(d[1, 4], d[2, 5], d[3, 6])
    expect_equal(
      opposite / max(opposite),
      rep(1, 3),
      tolerance = 1e-3,
      info = ty
    )
  }
})

test_that("kamada-kawai layout is deterministic", {
  cg <- caugi(
    A %-->% B + C,
    B %-->% D,
    C %-->% D,
    class = "DAG"
  )

  layout1 <- caugi_layout(cg, method = "kamada-kawai")
  layout2 <- caugi_layout(cg, method = "kamada-kawai")
  layout3 <- caugi_layout(cg, method = "kamada-kawai")

  # All three should be identical
  expect_identical(layout1, layout2)
  expect_identical(layout2, layout3)
})

test_that("caugi_options can be queried", {
  opts <- caugi_options()

  expect_type(opts, "list")
  expect_true("plot" %in% names(opts))
  expect_type(opts$plot, "list")
})

test_that("caugi_options can set and get plot spacing", {
  old_opts <- caugi_options()
  on.exit(caugi_options(old_opts))

  # Set new spacing
  caugi_options(plot = list(spacing = grid::unit(2, "lines")))

  # Verify it was set
  opts <- caugi_options()
  expect_s3_class(opts$plot$spacing, "unit")
  expect_equal(as.numeric(opts$plot$spacing), 2)
})

test_that("caugi_options can set node_style defaults", {
  old_opts <- caugi_options()
  on.exit(caugi_options(old_opts))

  # Set node style
  caugi_options(
    plot = list(
      node_style = list(fill = "lightblue", padding = 3)
    )
  )

  opts <- caugi_options()
  expect_equal(opts$plot$node_style$fill, "lightblue")
  expect_equal(opts$plot$node_style$padding, 3)
})

test_that("caugi_options can set edge_style defaults", {
  old_opts <- caugi_options()
  on.exit(caugi_options(old_opts))

  # Set edge style
  caugi_options(
    plot = list(
      edge_style = list(arrow_size = 5, fill = "darkgray")
    )
  )

  opts <- caugi_options()
  expect_equal(opts$plot$edge_style$arrow_size, 5)
  expect_equal(opts$plot$edge_style$fill, "darkgray")
})

test_that("plot respects global node_style options", {
  old_opts <- caugi_options()
  on.exit(caugi_options(old_opts))

  # Set global node style
  caugi_options(
    plot = list(
      node_style = list(fill = "lightblue")
    )
  )

  cg <- caugi(A %-->% B)

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  p <- plot(cg)
  expect_s7_class(p, caugi_plot)

  # Verify grob was created (basic check that options didn't break plotting)
  expect_true(!is.null(p@grob))
})

test_that("plot arguments override global options", {
  old_opts <- caugi_options()
  on.exit(caugi_options(old_opts))

  # Set global node style
  caugi_options(
    plot = list(
      node_style = list(fill = "lightblue")
    )
  )

  cg <- caugi(A %-->% B)

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  # Override with argument
  p <- plot(cg, node_style = list(fill = "pink"))
  expect_s7_class(p, caugi_plot)
})

test_that("plot.caugi renders o-> edges with circles", {
  cg <- caugi(A %o->% B, class = "UNKNOWN")

  pdf(NULL)
  on.exit(dev.off())

  # Test that plot completes without error and renders circles
  expect_s7_class(plot(cg), caugi_plot)
})

test_that("plot.caugi renders o-o edges with circles on both ends", {
  cg <- caugi(A %o-o% B, class = "UNKNOWN")

  pdf(NULL)
  on.exit(dev.off())

  # Test that plot completes without error and renders circles
  expect_s7_class(plot(cg), caugi_plot)
})

test_that("plot.caugi styles <->, --o and custom edges", {
  register_caugi_edge("--<", "tail", "other", "directed", FALSE)
  on.exit(reset_caugi_registry())
  cg <- caugi(
    from = c("A", "B", "C"),
    edge = c("<->", "--o", "--<"),
    to = c("B", "C", "D"),
    class = "UNKNOWN"
  )

  pdf(NULL)
  on.exit(dev.off(), add = TRUE)

  p <- plot(cg, edge_style = list(partial = list(col = "green")))
  edge <- function(i) grid::getGrob(p@grob, paste0("edge.", i))
  expect_equal(edge(1)$arrow$ends, 3L) # arrowheads at both ends
  expect_equal(edge(2)$gp$col, "green")
  expect_null(edge(3)$arrow)
})

test_that("plot.caugi accepts circle_size for partial edges", {
  cg <- caugi(A %o->% B, B %o-o% C, class = "UNKNOWN")

  pdf(NULL)
  on.exit(dev.off())

  # Test that custom circle_size is accepted
  p <- plot(
    cg,
    edge_style = list(
      partial = list(circle_size = 2.5)
    )
  )
  expect_s7_class(p, caugi_plot)
})

test_that("plot.caugi with mixed edge types including partial", {
  cg <- caugi(
    A %-->% B,
    B %o->% C,
    C %o-o% D,
    class = "UNKNOWN"
  )

  pdf(NULL)
  on.exit(dev.off())

  # Test that mixed edge types render correctly
  expect_s7_class(plot(cg), caugi_plot)
})

test_that("caugi_layout handles disconnected components", {
  # Single isolated node
  cg1 <- caugi(
    A %-->% B + C,
    D
  )

  layout1 <- caugi_layout(cg1, method = "fruchterman-reingold")
  expect_s3_class(layout1, "data.frame")
  expect_equal(nrow(layout1), 4L)
  expect_true(all(is.finite(layout1$x)))
  expect_true(all(is.finite(layout1$y)))

  # Multiple disconnected components
  cg2 <- caugi(
    A %-->% B,
    C %-->% D,
    E
  )

  layout2 <- caugi_layout(cg2, method = "kamada-kawai")
  expect_s3_class(layout2, "data.frame")
  expect_equal(nrow(layout2), 5L)
  expect_true(all(is.finite(layout2$x)))
  expect_true(all(is.finite(layout2$y)))

  # Sugiyama with disconnected components
  layout3 <- caugi_layout(cg1, method = "sugiyama")
  expect_s3_class(layout3, "data.frame")
  expect_equal(nrow(layout3), 4L)
  expect_true(all(is.finite(layout3$x)))
  expect_true(all(is.finite(layout3$y)))
})

test_that("plot.caugi renders disconnected components", {
  cg <- caugi(
    A %-->% B + C,
    D,
    E %-->% F
  )

  pdf(NULL)
  on.exit(dev.off())

  # Should work with all layout methods
  expect_s7_class(plot(cg, layout = "fruchterman-reingold"), caugi_plot)
  expect_s7_class(plot(cg, layout = "kamada-kawai"), caugi_plot)
  expect_s7_class(plot(cg, layout = "sugiyama"), caugi_plot)
  expect_s7_class(plot(cg, layout = "auto"), caugi_plot)
})

test_that("plot.caugi asp parameter works", {
  cg <- caugi(A %-->% B + C, B %-->% D, class = "DAG")

  pdf(NULL)
  on.exit(dev.off())

  # asp = NULL should work (automatic aspect ratio)
  expect_s7_class(plot(cg, asp = NULL), caugi_plot)

  # asp = NA should work (automatic aspect ratio)
  expect_s7_class(plot(cg, asp = NA), caugi_plot)

  # asp = 1 should work (equal aspect ratio)
  expect_s7_class(plot(cg, asp = 1), caugi_plot)

  # asp = 2 should work (y-axis twice as tall)
  expect_s7_class(plot(cg, asp = 2), caugi_plot)

  # asp = 0.5 should work (x-axis twice as wide)
  expect_s7_class(plot(cg, asp = 0.5), caugi_plot)
})

test_that("plot.caugi fits the requested aspect ratio to the drawing panel", {
  cg <- caugi(A %-->% B)
  coords <- data.frame(name = c("A", "B"), x = c(0, 1), y = c(0, 1))

  pdf(NULL, width = 8, height = 8)
  on.exit(dev.off())
  p_auto <- plot(cg, layout = coords, main = "Graph")
  available <- p_auto@grob$children[["caugi.graph"]]$vp[[3]]

  for (asp in c(0.5, 1, 2)) {
    p <- plot(cg, layout = coords, asp = asp, main = "Graph")

    for (panel in list(c(8, 4), c(4, 8))) {
      grid::grid.newpage()
      grid::pushViewport(grid::viewport(
        width = panel[1] / 8,
        height = panel[2] / 8
      ))
      plot(p, newpage = FALSE)
      grid::seekViewport("caugi.vp")

      width <- grid::convertWidth(
        grid::unit(1, "native"),
        "mm",
        valueOnly = TRUE
      )
      height <- grid::convertHeight(
        grid::unit(1, "native"),
        "mm",
        valueOnly = TRUE
      )
      expect_equal(height / width, asp)

      grid::upViewport()
      available_width <- grid::convertWidth(
        available$width,
        "mm",
        valueOnly = TRUE
      )
      available_height <- grid::convertHeight(
        available$height,
        "mm",
        valueOnly = TRUE
      )
      expect_equal(max(width / available_width, height / available_height), 1)
    }
  }
})

# ──────────────────────────────────────────────────────────────────────────────
# ─────────────────────────── Tiered plotting ──────────────────────────────────
# ──────────────────────────────────────────────────────────────────────────────

test_that("plot with tiers as data.frame works", {
  cg <- caugi(
    A %-->% B + C,
    B %-->% D,
    C %-->% D,
    class = "DAG"
  )

  tiers_df <- data.frame(
    name = c("A", "B", "C", "D"),
    tier = c(1, 2, 2, 3)
  )

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(plot(cg, tiers = tiers_df), caugi_plot)
})

test_that("plot with tiers orientation='columns' works", {
  cg <- caugi(
    A %-->% B + C,
    B %-->% D,
    C %-->% D,
    class = "DAG"
  )

  tiers_list <- list(
    tier1 = "A",
    tier2 = c("B", "C"),
    tier3 = "D"
  )

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(
    plot(cg, tiers = tiers_list, orientation = "columns"),
    caugi_plot
  )
})

test_that("plot with tier_style and label_style works", {
  cg <- caugi(
    A %-->% B + C,
    B %-->% D,
    C %-->% D,
    class = "DAG"
  )

  tiers_list <- list(
    tier1 = "A",
    tier2 = c("B", "C"),
    tier3 = "D"
  )

  tier_style <- list(
    global = list(
      labels = c("Input", "Middle", "Output"),
      label_style = list(col = "red", fontsize = 12)
    ),
    by_tier = list(
      tier1 = list(
        label_style = list(col = "blue", fontsize = 14)
      )
    )
  )

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(
    plot(
      cg,
      tiers = tiers_list,
      tier_style = tier_style
    ),
    caugi_plot
  )
})

test_that("a numeric tier_style padding is read as mm", {
  cg <- caugi(A %-->% B, B %-->% C, class = "DAG")

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(
    plot(
      cg,
      tiers = list(a = "A", b = c("B", "C")),
      tier_style = list(boxes = TRUE, padding = 3)
    ),
    caugi_plot
  )
})

test_that("plot with tiers orientation='rows' and labels works", {
  cg <- caugi(
    A %-->% B + C,
    B %-->% D,
    C %-->% D,
    class = "DAG"
  )

  tiers_list <- list(
    tier1 = "A",
    tier2 = c("B", "C"),
    tier3 = "D"
  )

  tier_style <- list(
    global = list(
      labels = c("Input", "Middle", "Output")
    )
  )

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(
    plot(
      cg,
      tiers = tiers_list,
      orientation = "rows",
      tier_style = tier_style
    ),
    caugi_plot
  )
})

test_that("plot nodes without labels uses nullGrob", {
  cg <- caugi(
    A %-->% B,
    class = "DAG"
  )

  pdf(NULL)
  on.exit(dev.off())

  # Plot without node labels
  p <- plot(cg, node_style = list(label = FALSE))
  expect_s7_class(p, caugi_plot)
})

test_that("plot renders o-> edge circles at tail", {
  cg <- caugi(A %o->% B, class = "UNKNOWN")

  pdf(NULL)
  on.exit(dev.off())

  # Test with custom circle size
  p <- plot(cg, edge_style = list(partial = list(circle_size = 3)))
  expect_s7_class(p, caugi_plot)
})

test_that("plot renders o-o edge circles at both ends", {
  cg <- caugi(A %o-o% B, class = "UNKNOWN")

  pdf(NULL)
  on.exit(dev.off())

  # Test that circles render at both ends
  p <- plot(cg)
  expect_s7_class(p, caugi_plot)

  # Test with custom circle size
  p2 <- plot(cg, edge_style = list(partial = list(circle_size = 2)))
  expect_s7_class(p2, caugi_plot)
})

test_that("reciprocal edges follow separate symmetric curves", {
  cg <- caugi(A %-->% B, B %-->% A, class = "UNKNOWN")
  layout <- data.frame(name = c("A", "B"), x = c(0, 1), y = 0)

  pdf(NULL)
  on.exit(dev.off())
  for (route in c(TRUE, FALSE)) {
    print(plot(cg, layout = layout, edge_style = list(route = route)))
    grid::grid.force()
    a <- grid::grid.get("edge.1")$children[[1L]]
    b <- grid::grid.get("edge.2")$children[[1L]]
    expect_gt(length(a$x), 2L)
    expect_equal(as.numeric(a$x), rev(as.numeric(b$x)))
    y_sum <- as.numeric(a$y) + rev(as.numeric(b$y))
    expect_equal(diff(range(y_sum)), 0, tolerance = 1e-8)
    expect_gt(min(as.numeric(a$y)), max(as.numeric(b$y)))
    expect_identical(a$arrow, b$arrow)
  }
})

test_that("three parallel edges retain a straight middle edge and endpoint marks", {
  cg <- caugi(A %-->% B, A %<->% B, B %-->% A, class = "UNKNOWN")
  layout <- data.frame(name = c("A", "B"), x = c(0, 1), y = 0)

  pdf(NULL)
  on.exit(dev.off())
  print(plot(cg, layout = layout))
  grid::grid.force()
  a <- grid::grid.get("edge.1")$children[[1L]]
  middle <- grid::grid.get("edge.2")$children[[1L]]
  b <- grid::grid.get("edge.3")$children[[1L]]
  expect_length(middle$x, 2L)
  expect_equal(
    middle$arrow,
    grid::arrow(length = grid::unit(2, "mm"), ends = "both", type = "closed")
  )
  expect_gt(length(a$x), 2L)
  expect_gt(length(b$x), 2L)

  cg <- caugi(A %o->% B, A %o-o% B, class = "UNKNOWN")
  print(plot(
    cg,
    layout = layout,
    edge_style = list(partial = list(circle_size = 2))
  ))
  grid::grid.force()
  a <- grid::grid.get("edge.1")$children
  b <- grid::grid.get("edge.2")$children
  expect_gt(length(a[[1L]]$x), 2L)
  expect_gt(length(b[[1L]]$x), 2L)
  expect_length(a, 2L)
  expect_length(b, 3L)
  expect_equal(a[[2L]]$r, grid::unit(2, "mm"))
  expect_equal(b[[2L]]$r, grid::unit(2, "mm"))
  expect_false(identical(a[[2L]]$y, b[[2L]]$y))
})

test_that("plot draws directed self-loops across layouts", {
  cg <- caugi(A %-->% A, A %-->% B, class = "UNKNOWN")
  coincident <- data.frame(name = c("A", "B"), x = c(0, 0), y = c(0, 0))

  pdf(NULL)
  on.exit(dev.off())

  for (layout in list("auto", "fruchterman-reingold", coincident)) {
    print(plot(cg, layout = layout))
    grid::grid.force()

    loop <- grid::grid.get("edge.1")$children[[1L]]
    ordinary <- grid::grid.get("edge.2")$children[[1L]]
    expect_gt(diff(range(as.numeric(loop$x))), 0)
    expect_gt(diff(range(as.numeric(loop$y))), 0)
    expect_length(ordinary$x, 2L)
    expect_equal(loop$arrow, ordinary$arrow)
  }
})

test_that("parallel self-loops retain their endpoint marks and styles", {
  cg <- caugi(A %<->% A, A %o-o% A, class = "UNKNOWN")

  pdf(NULL)
  on.exit(dev.off())
  print(plot(
    cg,
    edge_style = list(
      route = FALSE,
      bidirected = list(col = "blue", arrow_size = 4),
      partial = list(circle_size = 2)
    )
  ))
  grid::grid.force()

  bidirected <- grid::grid.get("edge.1")$children[[1L]]
  partial <- grid::grid.get("edge.2")$children
  expect_equal(
    bidirected$arrow,
    grid::arrow(length = grid::unit(4, "mm"), ends = "both", type = "closed")
  )
  expect_identical(bidirected$gp$col, "blue")
  expect_gt(length(partial[[1L]]$x), 2L)
  expect_false(identical(bidirected$x, partial[[1L]]$x))
  expect_length(partial, 3L)
  expect_equal(partial[[2L]]$r, grid::unit(2, "mm"))
  expect_equal(partial[[3L]]$r, grid::unit(2, "mm"))
  expect_false(identical(
    grid::unit.c(partial[[2L]]$x, partial[[2L]]$y),
    grid::unit.c(partial[[3L]]$x, partial[[3L]]$y)
  ))
})

test_that("a self-loop clears nearby nodes along its entire curve", {
  cg <- caugi(A %-->% A, B, C, D, class = "UNKNOWN")
  layout <- data.frame(
    name = LETTERS[1:4],
    x = c(0, 7, 0, 65),
    y = c(0, 5, 14, 65)
  )

  pdf(NULL, width = 3, height = 3)
  on.exit(dev.off())
  print(plot(cg, layout = layout))
  grid::grid.force()
  grid::downViewport("caugi.vp")

  loop <- grid::grid.get("edge.1")$children[[1L]]
  for (i in 2:4) {
    node <- grid::grid.get(paste0("node.", i))
    dx <- as.numeric(loop$x) - grid::convertX(node$x, "mm", valueOnly = TRUE)
    dy <- as.numeric(loop$y) - grid::convertY(node$y, "mm", valueOnly = TRUE)
    radius <- grid::convertWidth(node$r, "mm", valueOnly = TRUE)
    expect_gt(min(sqrt(dx^2 + dy^2)), radius)
  }
})

test_that("large endpoint circles leave the self-loop curve visible", {
  cg <- caugi(A %o-o% A, class = "UNKNOWN")

  pdf(NULL)
  on.exit(dev.off())

  for (size in list(5, c(1, 5, 3))) {
    expect_no_warning(print(plot(cg, edge_style = list(circle_size = size))))
    grid::grid.force()

    children <- grid::grid.get("edge.1")$children
    loop <- children[[1L]]
    largest <- which.max(size)
    centers <- vapply(
      children[2:3],
      function(circle) {
        c(as.numeric(circle$x[largest]), as.numeric(circle$y[largest]))
      },
      numeric(2)
    )
    expect_gt(sqrt(sum((centers[, 1L] - centers[, 2L])^2)), 2 * max(size))

    clearance <- vapply(
      seq_len(2L),
      function(i) {
        dx <- as.numeric(loop$x) - centers[1L, i]
        dy <- as.numeric(loop$y) - centers[2L, i]
        sqrt(dx^2 + dy^2) - max(size)
      },
      numeric(length(loop$x))
    )
    expect_gt(max(pmin(clearance[, 1L], clearance[, 2L])), 1)
    expect_equal(children[[2L]]$r, grid::unit(size, "mm"))
    expect_equal(children[[3L]]$r, grid::unit(size, "mm"))
  }
})

test_that("nested self-loops fit within a narrow device", {
  cg <- caugi(
    LongerLabel %---% LongerLabel,
    LongerLabel %-->% LongerLabel,
    LongerLabel %<->% LongerLabel,
    class = "UNKNOWN"
  )

  pdf(NULL, width = 38 / 25.4, height = 49 / 25.4)
  on.exit(dev.off())
  print(plot(cg))
  grid::grid.force()
  grid::downViewport("caugi.vp")

  paths <- lapply(seq_len(3L), function(i) {
    loop <- grid::grid.get(paste0("edge.", i))$children[[1L]]
    loc <- grid::deviceLoc(loop$x, loop$y, valueOnly = TRUE)
    expect_true(all(loc$x > 0 & loc$x < 38 / 25.4))
    expect_true(all(loc$y > 0 & loc$y < 49 / 25.4))
    loc
  })
  expect_length(unique(paths), 3L)
})

test_that("plot-grobs internal branches are covered", {
  # n_tiers == 0 branch
  coords0 <- data.frame(name = character(), x = numeric(), y = numeric())
  tier_style <- list(
    global = list(
      boxes = TRUE,
      labels = character(0),
      padding = grid::unit(1, "mm"),
      fill = "grey95",
      col = "grey70",
      lwd = 1,
      lty = 1,
      alpha = 1,
      label_style = list(col = "black", fontsize = 9)
    ),
    by_tier = list()
  )
  tiers0 <- caugi:::make_tiers(
    circle_grobs = grid::gList(),
    coords = coords0,
    tiers = list(),
    tier_style = tier_style,
    orientation = "rows"
  )
  expect_true(length(tiers0$grobs) >= 1L)

  # Recycled labels + empty tier skip branch
  coords <- data.frame(name = c("A", "B"), x = c(0.2, 0.8), y = c(0.5, 0.5))
  circles <- grid::gList(
    grid::circleGrob(
      x = grid::unit(0.2, "npc"),
      y = grid::unit(0.5, "npc"),
      r = grid::unit(1, "mm")
    ),
    grid::circleGrob(
      x = grid::unit(0.8, "npc"),
      y = grid::unit(0.5, "npc"),
      r = grid::unit(1, "mm")
    )
  )
  tier_style$global$labels <- c("Tier")
  tiers_gap <- c(A = 0L, B = 2L)
  tiers_gap_out <- caugi:::make_tiers(
    circle_grobs = circles,
    coords = coords,
    tiers = tiers_gap,
    tier_style = tier_style,
    orientation = "rows"
  )
  expect_true(length(tiers_gap_out$grobs) >= 1L)

  # make_nodes() branch where labels are omitted -> nullGrob labels
  node_style <- list(
    global = list(fill = "white", col = "black", lwd = 1, size = 1),
    by_node = list()
  )
  label_style <- list(col = "black", fontsize = 10)
  nodes_out <- caugi:::make_nodes(
    coords = data.frame(name = "A", x = 0.5, y = 0.5),
    labels = character(0),
    node_style = node_style,
    label_style = label_style
  )
  expect_s3_class(nodes_out$label_grobs[[1]], "null")

  # Zero-length edge branches (including o-> and o-o circles).
  pdf(NULL)
  on.exit(dev.off(), add = TRUE)
  grid::grid.newpage()
  grid::pushViewport(grid::viewport(xscale = c(0, 1), yscale = c(0, 1)))

  eg_o_to <- caugi:::make_edge_grob(
    x0 = 0.5,
    y0 = 0.5,
    x1 = 0.5,
    y1 = 0.5,
    r_from = grid::unit(1, "mm"),
    r_to = grid::unit(1, "mm"),
    edge_type = "o->",
    circle_size = 2
  )
  c1 <- caugi:::makeContent.caugi_edge_grob(eg_o_to)
  expect_equal(length(c1$children), 2L)

  eg_o_o <- caugi:::make_edge_grob(
    x0 = 0.5,
    y0 = 0.5,
    x1 = 0.5,
    y1 = 0.5,
    r_from = grid::unit(1, "mm"),
    r_to = grid::unit(1, "mm"),
    edge_type = "o-o",
    circle_size = 2
  )
  c2 <- caugi:::makeContent.caugi_edge_grob(eg_o_o)
  expect_equal(length(c2$children), 3L)
})

test_that("plotting empty graph gives clear error", {
  cg_empty <- caugi(class = "DAG")

  expect_error(
    plot(cg_empty),
    "Cannot plot an empty graph \\(0 nodes\\)\\."
  )
})

test_that("plot rejects negative or non-positive style sizes", {
  cg <- caugi(A %-->% B, class = "DAG")
  expect_error(
    plot(cg, node_style = list(size = 0)),
    "`size` in `node_style` must be a positive number"
  )
  expect_error(
    plot(cg, node_style = list(by_node = list(A = list(padding = -1)))),
    "`padding` in `node_style` must be a number >= 0"
  )
  expect_error(
    plot(cg, edge_style = list(directed = list(arrow_size = -2))),
    "`arrow_size` in `edge_style`"
  )
  expect_error(
    plot(cg, edge_style = list(by_edge = list(A = list(B = list(lwd = "x"))))),
    "`lwd` in `edge_style`"
  )
  expect_s7_class(plot(cg, edge_style = list(lwd = NULL)), caugi_plot)
  # A node may be named like a style key.
  cg2 <- caugi(size %-->% lwd, class = "DAG")
  expect_s7_class(
    plot(cg2, node_style = list(by_node = list(size = list(fill = "red")))),
    caugi_plot
  )
})

test_that("plot layout validation branch is covered", {
  cg <- caugi(
    from = LETTERS[1:7],
    edge = rep("-->", 7),
    to = LETTERS[2:8],
    class = "DAG"
  )
  bad_layout <- data.frame(
    name = rep("A", 8),
    x = seq(0, 1, length.out = 8),
    y = seq(0, 1, length.out = 8)
  )
  expect_error(
    plot(cg, layout = bad_layout),
    "and 2 more"
  )
})

test_that("plot routes edges around collinear nodes by default", {
  cg <- caugi(A %---% B + C, B %---% C)
  layout <- .layout_tiered(
    cg,
    list(c("A", "B", "C")),
    orientation = "rows"
  )

  pdf(NULL)
  on.exit(dev.off())

  # Routing on by default
  expect_s7_class(plot(cg, layout = layout), caugi_plot)
  # Routing can be disabled globally
  expect_s7_class(
    plot(cg, layout = layout, edge_style = list(route = FALSE)),
    caugi_plot
  )
})

test_that("plot accepts a factor name column in a precomputed layout", {
  cg <- caugi(A %-->% B, class = "DAG")
  layout <- caugi_layout(cg)
  layout$name <- factor(layout$name)

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(plot(cg, layout = layout), caugi_plot)
})

test_that("plot routing works for partial edge types", {
  cg <- caugi(A %o-o% B + C, B %o-o% C, class = "UNKNOWN")
  layout <- .layout_tiered(
    cg,
    list(c("A", "B", "C")),
    orientation = "rows"
  )

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(plot(cg, layout = layout), caugi_plot)
})

test_that("plot routing can be disabled per edge type", {
  cg <- caugi(A %-->% B + C, B %-->% C, class = "DAG")
  layout <- .layout_tiered(
    cg,
    list(c("A", "B", "C")),
    orientation = "rows"
  )

  pdf(NULL)
  on.exit(dev.off())

  expect_s7_class(
    plot(
      cg,
      layout = layout,
      edge_style = list(directed = list(route = FALSE))
    ),
    caugi_plot
  )
})

test_that("plot does not amplify tiny coordinate differences", {
  cg <- caugi(A %---% B)
  pdf(NULL)
  on.exit(dev.off())

  layouts <- list(
    caugi_layout(cg),
    data.frame(name = c("A", "B"), x = c(0, 1), y = c(0, 1e-17)),
    data.frame(name = c("A", "B"), x = c(0, 1e-17), y = c(0, 1)),
    data.frame(name = c("A", "B"), x = c(0, 1), y = c(4, 4)),
    data.frame(name = c("A", "B"), x = c(4, 4), y = c(0, 1))
  )
  for (coords in layouts) {
    for (asp in list(NA, NULL, 1)) {
      p <- plot(cg, layout = coords, asp = asp)
      vp <- p@grob$children[["caugi.graph"]]$vp[[3]]
      scaled_dx <- diff(coords$x) / diff(vp$xscale)
      scaled_dy <- diff(coords$y) / diff(vp$yscale)
      expect_equal(scaled_dx, diff(coords$x))
      expect_equal(scaled_dy, diff(coords$y))
      expect_no_error(grid::grid.draw(p@grob))
    }
  }
})

test_that("plot handles coincident coordinates and a single node", {
  pdf(NULL)
  on.exit(dev.off())

  for (cg in list(caugi(A %---% B), caugi(nodes = "A"))) {
    coords <- data.frame(name = nodes(cg)$name, x = 3, y = 7)
    p <- plot(cg, layout = coords)
    vp <- p@grob$children[["caugi.graph"]]$vp[[3]]
    expect_equal(vp$xscale, c(2, 4))
    expect_equal(vp$yscale, c(6, 8))
    expect_no_error(grid::grid.draw(p@grob))
  }
})

test_that("a layout function may return rows in any order (#427)", {
  cg <- caugi(A %-->% B, B %-->% C, class = "DAG")
  f <- function(x, ...) {
    data.frame(name = c("C", "B", "A"), x = c(0, 0.5, 1), y = c(0, 0.5, 1))
  }
  node_gtree <- plot(cg, layout = f)@grob$children[["caugi.graph"]]$children[[
    "node_gtree"
  ]]
  texts <- Filter(function(g) inherits(g, "text"), node_gtree$children)
  label_x <- stats::setNames(
    vapply(
      texts,
      function(g) grid::convertX(g$x, "native", valueOnly = TRUE),
      numeric(1)
    ),
    vapply(texts, function(g) g$label, character(1))
  )
  expect_equal(label_x[c("A", "B", "C")], c(A = 1, B = 0.5, C = 0))

  missing_c <- function(x, ...) data.frame(name = c("A", "B"), x = 0:1, y = 0:1)
  expect_error(
    plot(cg, layout = missing_c),
    "Layout has 2 rows but graph has 3 nodes"
  )
  expect_error(
    plot(cg, layout = function(x, ...) data.frame(name = "A", x = 0, y = 0)),
    "Layout has 1 row but graph has 3 nodes"
  )
  expect_error(
    plot(caugi(A), layout = missing_c),
    "Layout has 2 rows but graph has 1 node$"
  )
})
