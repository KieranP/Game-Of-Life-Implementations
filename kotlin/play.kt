public class Play {
  public companion object {
    private const val WORLD_WIDTH: Int = 150
    private const val WORLD_HEIGHT: Int = 40
    private const val CLEAR_SCREEN: String = "\u001b[?2026h\u001b[H\u001b[2J"
    private const val SHOW_SCREEN: String = "\u001b[?2026l"

    public fun run() {
      val world = World(
        width = WORLD_WIDTH,
        height = WORLD_HEIGHT,
      )

      val minimal = System.getenv("MINIMAL") == "1"

      if (!minimal) {
        println(world.render())
      }

      var totalTick = 0.0
      var lowestTick = Double.POSITIVE_INFINITY
      var totalRender = 0.0
      var lowestRender = Double.POSITIVE_INFINITY

      while (true) {
        val tickStart = System.nanoTime()
        world.doTick()
        val tickFinish = System.nanoTime()
        val tickTime = (tickFinish - tickStart).toDouble()
        totalTick += tickTime
        lowestTick = minOf(lowestTick, tickTime)
        val avgTick = (totalTick / world.tick)

        val renderStart = System.nanoTime()
        val rendered = world.render()
        val renderFinish = System.nanoTime()
        val renderTime = (renderFinish - renderStart).toDouble()
        totalRender += renderTime
        lowestRender = minOf(lowestRender, renderTime)
        val avgRender = (totalRender / world.tick)

        if (!minimal) {
          print(CLEAR_SCREEN)
        }

        println(
          String.format(
            "#%d - World Tick (L: %.3f; A: %.3f) - Rendering (L: %.3f; A: %.3f)",
            world.tick,
            _f(lowestTick),
            _f(avgTick),
            _f(lowestRender),
            _f(avgRender)
          )
        )

        if (!minimal) {
          println(rendered + SHOW_SCREEN)
        }
      }
    }

    private fun _f(value: Double): Double {
      // nanoseconds -> milliseconds
      return value / 1_000_000
    }
  }
}

public fun main() {
  Play.run()
}
