# Typescape

A typing game set in a cave. Type the words to keep running and to jump, before the time runs out. Made with Godot 4.

![Running through level 1](docs/level.png)

![The main menu](docs/menu.png)

## How to play

Two words are always on screen.

- Type the **Run** word to start running, and to keep going.
- Type the **Jump** word to jump.

Each word adds a second and a half. The run ends if you hit something or the time is gone, and your words per minute are shown at the end. Level 1 is all speed, and level 2 adds obstacles.

## Run it

Open `project.godot` in Godot 4.3 or later and press Play.

`tests/play.gd` is a robot that types its way through a level to check it can be finished:

```
godot --headless --fixed-fps 60 --path . -s tests/play.gd -- 1
```

## Credits

A team project by Utsav Adhikari, Axzyte, sthaarwin and bivamshu. The original repository is [Brook07/Project-TYPESCAPE](https://github.com/Brook07/Project-TYPESCAPE).

The licence for the tile art is in `assets/Tilemap assets/License.txt`.
