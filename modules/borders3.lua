hl.config({
  general = {
    border_size = 2,
    col = {
      active_border = {
        colors = { '#b1f1c2', '#353b36' },
        angle = 90
      },
      inactive_border = '#353b36', 
    },
  },
})

hl.curve("linear", { type = "bezier", points = { {0, 0}, {1, 1} } })

-- 2. Correct Syntax for Animations: Pass a single flat table
hl.animation({ leaf = "borderangle", enabled = true, speed = 20, bezier = "linear", style = "loop" })
