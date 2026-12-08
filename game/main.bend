# Breakout — the window. Run: wsl -e bash -lc "cd /mnt/d/Documents/Projects/Bend/game && ~/.bend/bin/bend main.bend"
# Left/right arrow keys move the paddle, Esc or closing the window quits.
import Base
import ./breakout.bend as B

def main() -> IO(Unit):
  App.run(~B.Game, ~App{B.view, B.tick}, "Breakout", 512, 512, B.init())
