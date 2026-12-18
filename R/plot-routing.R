# Edge routing geometry helpers
#
# These functions are deliberately pure: they operate on plain numeric
# coordinates (in millimeters) with no dependency on grid graphics state, so
# they can be unit tested without an open graphics device. They are used by
# `makeContent.caugi_edge_grob()` (R/plot-grobs.R) at draw time to bend edges
# around non-incident nodes, separate parallel edges, and draw self-loops.

# Draw a cubic Bezier between two points on a node's border. The control
# points extend along the same radii, so endpoint marks point at the node.
.self_loop_path <- function(
  cx,
  cy,
  radius,
  width,
  height,
  ox,
  oy,
  or,
  index,
  circles = c(0, 0)
) {
  t <- seq(0, 1, length.out = 41L)
  u <- 1 - t
  bend <- 3 * u * t

  # Widen the gap between the ports when the endpoint circles need it.
  circle <- max(circles)
  opening <- pi / 6
  if (circle > 0) {
    separation <- (circle + 0.5) / (radius + circle)
    opening <- max(opening, asin(min(separation, sin(pi / 3))))
  }
  forward <- cos(opening)
  port_x <- radius * forward
  port_y <- radius * sin(opening)
  # Three quarters of the handle length contributes to the loop tip.
  # Size it to clear both the node and the circles by at least 2 mm.
  depth <- max(radius - port_x, circle * (1 + forward))
  min_reach <- (depth + 2) * 4 / 3
  reach <- max(8, radius, min_reach + 1)

  angles <- c(0, pi / 2, pi, -pi / 2, pi / 4, 3 * pi / 4, -3 * pi / 4, -pi / 4)
  dx <- cos(angles)
  dy <- sin(angles)
  curve <- function(reach) {
    along <- port_x + bend * reach
    across <- (u^3 - t^3) *
      port_y +
      bend * (u - t) * (port_y + reach * tan(opening))
    list(
      x = cx + outer(along, dx) - outer(across, dy),
      y = cy + outer(along, dy) + outer(across, dx)
    )
  }

  path <- curve(reach)
  ports <- outer(c(opening, -opening), angles, "+")
  mark_x <- cx + (radius + circles) * cos(ports)
  mark_y <- cy + (radius + circles) * sin(ports)

  # The graph viewport is inset by at least the node radius. Choose among
  # loops whose curve and marks fit, or use the side with the least overhang.
  room <- pmin(
    apply(rbind(path$x, mark_x - circles), 2L, min),
    width - apply(rbind(path$x, mark_x + circles), 2L, max),
    apply(rbind(path$y, mark_y - circles), 2L, min),
    height - apply(rbind(path$y, mark_y + circles), 2L, max)
  )
  sides <- which(room >= min(-radius, max(room)))

  # Shorter handles nest extra loops toward the node and keep them inside
  # the bounds of the outer curve and its ports.
  layer <- (index - 1L) %/% length(sides)
  if (layer > 0L) {
    path <- curve(min_reach + (reach - min_reach) / (layer + 1L))
  }

  if (length(ox) > 0L) {
    clearance <- vapply(
      sides,
      function(i) {
        line_gap <- .path_clearance(path$x[, i], path$y[, i], ox, oy, or)
        mark_dist <- sqrt(
          outer(mark_x[, i], ox, "-")^2 + outer(mark_y[, i], oy, "-")^2
        )
        min(line_gap, sweep(mark_dist - circles, 2L, or, "-"))
      },
      numeric(1)
    )
    sides <- sides[order(clearance, decreasing = TRUE)]
  }
  side <- sides[1L + (index - 1L) %% length(sides)]
  list(
    x = path$x[, side],
    y = path$y[, side],
    t0 = c(cos(ports[1L, side]), sin(ports[1L, side])),
    t1 = -c(cos(ports[2L, side]), sin(ports[2L, side]))
  )
}

# Distance from a point to a line segment.
#
# Computes the Euclidean distance from point `(px, py)` to the segment
# `(ax, ay)`--`(bx, by)`, together with the clamped projection parameter `t`
# in `[0, 1]` locating the closest point on the segment
# (`(ax, ay) + t * ((bx, by) - (ax, ay))`).
#
# @param px,py Point coordinates, which may be vectors.
# @param ax,ay,bx,by Segment endpoint coordinates.
#
# @returns A list with `dist` (numeric distance) and `t` (numeric in `[0, 1]`).
#
# @keywords internal
.point_segment_dist <- function(px, py, ax, ay, bx, by) {
  dx <- bx - ax
  dy <- by - ay
  l2 <- dx * dx + dy * dy

  if (l2 <= 0) {
    # Degenerate (zero-length) segment: distance to the single point.
    t <- 0
    cx <- ax
    cy <- ay
  } else {
    t <- ((px - ax) * dx + (py - ay) * dy) / l2
    t <- pmax(0, pmin(1, t))
    cx <- ax + t * dx
    cy <- ay + t * dy
  }

  list(dist = sqrt((px - cx)^2 + (py - cy)^2), t = t)
}

# Minimum clearance between the drawn polyline and the obstacle circles.
.path_clearance <- function(x, y, ox, oy, or) {
  min(vapply(
    seq_len(length(x) - 1L),
    function(i) {
      d <- .point_segment_dist(ox, oy, x[i], y[i], x[i + 1L], y[i + 1L])
      min(d$dist - or)
    },
    numeric(1)
  ))
}

# Compute a routed edge path that avoids obstructing nodes.
#
# Works entirely in millimeters. The curve is built between the two node
# *centers* `(p0x, p0y)` and `(p2x, p2y)` so that, after clipping to the node
# borders, the edge appears to project radially from each center. The straight
# center-to-center segment is tested against a set of obstacle nodes (circle
# centers `(ox, oy)` with radii `or`). If no obstacle is closer than
# `or + clearance` (plus room for parallel edges), no obstacle routing is
# needed. When there is also no parallel offset, the function returns `NULL`.
# Otherwise it builds a cubic Bezier bowed perpendicular to the chord, away
# from the worst-violating obstacle if present. The
# curve is then clipped to each node boundary (trimming the parts within
# `r_from` of `(p0x, p0y)` and within `r_to` of `(p2x, p2y)`) and the surviving
# arc is returned sampled into `n` points.
#
# @param p0x,p0y,p2x,p2y Node *center* coordinates in mm.
# @param r_from,r_to Node radii in mm (used to clip the curve to the borders).
# @param ox,oy Numeric vectors of obstacle center coordinates in mm.
# @param or Numeric vector of obstacle radii in mm.
# @param clearance Extra mm of margin required beyond each obstacle radius.
# @param n Number of points to sample along the clipped curve (default 40).
# @param parallel_offset Signed position of the edge among parallel edges.
# @param parallel_span Largest absolute position in the group. All edges in a
#   group must use the same chord direction.
# @param viewport Width and height in mm, used to keep parallel curves visible.
#
# @returns A list with numeric vectors `x` and `y` of length `n` (the first and
#   last points lying on the respective node borders), or `NULL` when no
#   routing is needed or the curve cannot be fit between the borders.
#
# @keywords internal
route_edge_path <- function(
  p0x,
  p0y,
  p2x,
  p2y,
  r_from,
  r_to,
  ox,
  oy,
  or,
  clearance,
  n = 40L,
  parallel_offset = 0,
  parallel_span = 0,
  viewport = c(Inf, Inf)
) {
  n_obs <- length(ox)
  if (n_obs == 0 && parallel_span == 0 && parallel_offset == 0) {
    return(NULL)
  }

  dx <- p2x - p0x
  dy <- p2y - p0y
  seg_len <- sqrt(dx * dx + dy * dy)
  if (seg_len <= 0) {
    return(NULL)
  }

  handle_frac <- 0.2
  normal <- c(-dy, dx) / seg_len

  # Equally spaced control handles give parallel edges gentle, symmetric
  # curves. Limit the outermost bend for groups with many edges.
  spacing <- min(0.18, 0.6 / max(1, parallel_span)) * seg_len
  lower <- -Inf
  upper <- Inf
  if (parallel_span > 0 && all(is.finite(viewport))) {
    # Keep both control points within the viewport, including the margin
    # reserved for the node radii. Shift the group inward near a panel edge.
    p0 <- c(p0x, p0y)
    p2 <- c(p2x, p2y)
    c1 <- p0 + handle_frac * (p2 - p0)
    c2 <- p2 - handle_frac * (p2 - p0)
    margin <- min(r_from, r_to)
    axes <- abs(normal) > 1e-8
    lo <- ((-margin - pmin(c1, c2)) / normal)[axes]
    hi <- ((viewport + margin - pmax(c1, c2)) / normal)[axes]
    lower <- max(pmin(lo, hi))
    upper <- min(pmax(lo, hi))
    if (lower <= upper) {
      spacing <- min(spacing, (upper - lower) / (2 * parallel_span))
      lower <- lower + spacing * parallel_span
      upper <- upper - spacing * parallel_span
    } else {
      lower <- -Inf
      upper <- Inf
    }
  }

  # Find the worst violator: the obstacle whose required clearance is most
  # exceeded by its proximity to the center-to-center segment.
  worst_k <- 0L
  worst_violation <- 0
  worst_side <- 1
  worst_t <- 0.5

  for (i in seq_len(n_obs)) {
    ps <- .point_segment_dist(ox[i], oy[i], p0x, p0y, p2x, p2y)
    needed <- or[i] + clearance
    # Reserve room for the whole group when routing around an obstacle.
    tt <- max(0.15, min(0.85, ps$t))
    violation <- needed - ps$dist + 3 * tt * (1 - tt) * spacing * parallel_span
    if (violation > worst_violation) {
      worst_violation <- violation
      worst_k <- i
      worst_t <- ps$t
      # Signed side of the obstacle relative to the directed chord P0->P2
      # (cross product z-component): +1 left, -1 right.
      worst_side <- sign(dx * (oy[i] - p0y) - dy * (ox[i] - p0x))
      if (worst_side == 0) {
        worst_side <- 1
      }
    }
  }

  # Build a cubic Bezier bowed away from the obstacle. Compared with a
  # quadratic, placing the control handles only partway along the chord
  # (`handle_frac`) makes the curve leave each node at a steeper angle, so it
  # reads as projecting from the center and its endpoint marks separate from
  # other edges meeting the same node. `h` is the perpendicular offset of the
  # control points; it is sized so the curve clears the obstacle (whose
  # required perpendicular displacement is `worst_violation`) at its projection
  # `worst_t`, where the cubic reaches `3 * t * (1 - t) * h`.
  shift <- 0
  if (worst_k != 0L) {
    tt <- max(0.15, min(0.85, worst_t))
    bend <- (worst_violation + 0.5) / (3 * tt * (1 - tt))
    # Also bow at least a little so short, barely-grazing edges still curve
    # visibly rather than looking kinked.
    shift <- -worst_side * max(bend, 0.06 * seg_len)
    if (shift < lower || shift > upper) {
      # When the preferred side lacks room, try passing on the other side.
      ps <- .point_segment_dist(ox[worst_k], oy[worst_k], p0x, p0y, p2x, p2y)
      other <- worst_side * (abs(shift) + 2 * ps$dist / (3 * tt * (1 - tt)))
      if (other >= lower && other <= upper) {
        shift <- other
      }
    }
  }
  h <- max(lower, min(upper, shift)) + parallel_offset * spacing
  if (h == 0) {
    return(NULL)
  }

  p1x <- p0x + handle_frac * dx + h * normal[1L]
  p1y <- p0y + handle_frac * dy + h * normal[2L]
  p2cx <- p0x + (1 - handle_frac) * dx + h * normal[1L]
  p2cy <- p0y + (1 - handle_frac) * dy + h * normal[2L]

  qx <- function(u) {
    (1 - u)^3 *
      p0x +
      3 * (1 - u)^2 * u * p1x +
      3 * (1 - u) * u^2 * p2cx +
      u^3 * p2x
  }
  qy <- function(u) {
    (1 - u)^3 *
      p0y +
      3 * (1 - u)^2 * u * p1y +
      3 * (1 - u) * u^2 * p2cy +
      u^3 * p2y
  }
  d_from <- function(u) sqrt((qx(u) - p0x)^2 + (qy(u) - p0y)^2)
  d_to <- function(u) sqrt((qx(u) - p2x)^2 + (qy(u) - p2y)^2)

  # If a node is large enough to swallow the whole curve, give up and let the
  # caller fall back to the straight (clipped) edge.
  if (d_from(1) <= r_from || d_to(0) <= r_to) {
    return(NULL)
  }

  # Clip to the node borders by bisection: the distance from each center grows
  # monotonically as we move into the curve, so we can locate the parameter at
  # which the curve crosses each border.
  u_start <- .bisect_u(d_from, r_from, increasing = TRUE)
  u_end <- .bisect_u(d_to, r_to, increasing = FALSE)
  if (u_start >= u_end) {
    return(NULL)
  }

  u <- seq(u_start, u_end, length.out = n)
  list(x = qx(u), y = qy(u))
}

# Locate the curve parameter where a (monotone) distance function crosses a
# target value, via bisection on `[0, 1]`.
#
# When `increasing = TRUE`, `f` grows from 0 at `u = 0`; we return the smallest
# `u` with `f(u) >= target`. When `increasing = FALSE`, `f` grows toward `u = 0`
# (it is 0 at `u = 1`); we return the largest `u` with `f(u) >= target`.
#
# @keywords internal
.bisect_u <- function(f, target, increasing) {
  lo <- 0
  hi <- 1
  for (k in seq_len(40)) {
    mid <- (lo + hi) / 2
    inside <- f(mid) < target
    if (increasing) {
      if (inside) lo <- mid else hi <- mid
    } else {
      if (inside) hi <- mid else lo <- mid
    }
  }
  if (increasing) hi else lo
}
