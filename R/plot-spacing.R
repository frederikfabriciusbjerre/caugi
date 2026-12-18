# Find positions along one axis that leave room for the circles while
# preserving their order on that axis and their positions on the other.
.space_node_axis <- function(along, across, radii, extent, gap) {
  idx <- order(along)
  along <- along[idx]
  across <- across[idx]
  radii <- radii[idx]
  n <- length(along)

  # The graph viewport already reserves the largest radius on each side.
  # Smaller nodes can use the unused space in that margin.
  margin <- max(radii) - radii
  lower <- -margin
  latest <- extent + margin

  # With the other axis fixed, this is the remaining separation needed.
  required_distance <- function(i, j) {
    sqrt(pmax(0, (radii[i] + radii[j] + gap)^2 - (across[i] - across[j])^2))
  }

  # Work backward to reserve enough room for every subsequent node.
  for (i in seq.int(n - 1L, 1L)) {
    after <- seq.int(i + 1L, n)
    latest[i] <- min(latest[i], latest[after] - required_distance(i, after))
  }
  if (any(latest < lower)) {
    return(NULL)
  }

  # Now keep each node as close to its original position as those bounds allow.
  shifted <- pmax(lower, pmin(along, latest))
  for (i in seq.int(2L, n)) {
    before <- seq_len(i - 1L)
    shifted[i] <- max(
      shifted[i],
      shifted[before] + required_distance(i, before)
    )
  }
  shifted[order(idx)]
}

.space_plot_nodes <- function(x, y, radii, width, height) {
  if (width <= 0 || height <= 0) {
    return(NULL)
  }

  # Leave room for edge endpoints as well as preventing circles from touching.
  min_gap <- 3
  idx <- order(x)
  last <- findInterval(x[idx] + radii[idx] + max(radii) + min_gap, x[idx])
  crowded <- FALSE
  for (i in which(last > seq_along(x))) {
    a <- idx[i]
    b <- idx[seq.int(i + 1L, last[i])]
    if (
      any((x[a] - x[b])^2 + (y[a] - y[b])^2 < (radii[a] + radii[b] + min_gap)^2)
    ) {
      crowded <- TRUE
      break
    }
  }
  if (!crowded) {
    return(NULL)
  }

  # If the panel cannot fit the desired clearance, still try to separate the
  # outlines. Keep the layout when neither axis has room.
  for (gap in c(5, min_gap, 0.1)) {
    new_x <- .space_node_axis(x, y, radii, width, gap)
    new_y <- .space_node_axis(y, x, radii, height, gap)
    if (!is.null(new_x) || !is.null(new_y)) {
      if (
        is.null(new_y) ||
          (!is.null(new_x) && sum((new_x - x)^2) < sum((new_y - y)^2))
      ) {
        return(list(x = new_x, y = y))
      }
      return(list(x = x, y = new_y))
    }
  }
  NULL
}

.fit_spaced_nodes <- function(position, radii, extent, keep_aspect) {
  radius <- max(radii)
  bounds <- function(centers) range(centers - radii, centers + radii)
  position <- lapply(position, function(centers) centers - mean(range(centers)))
  span <- vapply(position, function(centers) diff(range(centers)), numeric(1))

  # Stretch the centers and leave the circles at their original sizes.
  # The viewport reserves the largest radius beyond each side.
  stretch <- mapply(
    function(centers, span, limit) {
      if (span <= limit * .Machine$double.eps) {
        return(Inf)
      }

      excess <- function(scale) diff(bounds(centers * scale)) - limit
      if (excess(1) >= 0) {
        return(1)
      }

      upper <- limit / span
      if (excess(upper) <= 0) {
        return(upper)
      }
      stats::uniroot(excess, interval = c(1, upper), tol = 1e-8)$root
    },
    position,
    span,
    extent + 2 * radius
  )

  # One scale preserves the requested aspect ratio and keeps a nearly
  # horizontal or vertical arrangement from being stretched across the panel.
  if (keep_aspect || any(span <= radius) || any(is.infinite(stretch))) {
    stretch[] <- if (all(is.infinite(stretch))) 1 else min(stretch)
  }

  Map(
    function(centers, scale, size) {
      centers <- centers * scale
      centers - mean(bounds(centers)) + size / 2
    },
    position,
    stretch,
    extent
  )
}

#' @exportS3Method grid::makeContent
makeContent.caugi_graph_grob <- function(x) {
  # Adjustable layouts carry edge indices, even when they have no edges.
  if (is.null(x$edge_from)) {
    return(x)
  }

  node_tree <- x$children[["node_gtree"]]
  n <- length(node_tree$children) %/% 2L
  nodes <- node_tree$children[seq_len(n)]
  node_x <- vapply(
    nodes,
    function(node) {
      grid::convertX(node$x, "mm", valueOnly = TRUE)
    },
    numeric(1)
  )
  node_y <- vapply(
    nodes,
    function(node) {
      grid::convertY(node$y, "mm", valueOnly = TRUE)
    },
    numeric(1)
  )
  radii <- vapply(
    nodes,
    function(node) {
      grid::convertWidth(node$r, "mm", valueOnly = TRUE)
    },
    numeric(1)
  )
  extent <- c(
    grid::convertWidth(grid::unit(1, "npc"), "mm", valueOnly = TRUE),
    grid::convertHeight(grid::unit(1, "npc"), "mm", valueOnly = TRUE)
  )
  position <- .space_plot_nodes(node_x, node_y, radii, extent[1], extent[2])
  if (is.null(position)) {
    return(x)
  }
  position <- .fit_spaced_nodes(
    position,
    radii,
    extent,
    keep_aspect = !is.null(x$asp) && !is.na(x$asp)
  )

  node_x <- grid::convertX(grid::unit(position$x, "mm"), "native")
  node_y <- grid::convertY(grid::unit(position$y, "mm"), "native")
  for (i in seq_len(n)) {
    node_tree$children[[i]]$x <- node_x[i]
    node_tree$children[[i]]$y <- node_y[i]
    node_tree$children[[n + i]]$x <- node_x[i]
    node_tree$children[[n + i]]$y <- node_y[i]
  }
  x$children[["node_gtree"]] <- node_tree

  node_x <- as.numeric(node_x)
  node_y <- as.numeric(node_y)
  for (i in seq_along(x$edge_from)) {
    from <- x$edge_from[i]
    to <- x$edge_to[i]
    obstacles <- setdiff(seq_len(n), c(from, to))
    edge <- x$children[[i]]
    edge$x0 <- node_x[from]
    edge$y0 <- node_y[from]
    edge$x1 <- node_x[to]
    edge$y1 <- node_y[to]
    edge$obstacle_x <- node_x[obstacles]
    edge$obstacle_y <- node_y[obstacles]
    x$children[[i]] <- edge
  }
  x
}

# Preserve spacing when drawing previously saved plots.
#' @exportS3Method grid::makeContent
makeContent.caugi_spacing_grob <- makeContent.caugi_graph_grob
