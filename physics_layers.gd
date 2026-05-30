extends Node
## Shared 2D physics layer bitmasks. Top-down and sidescroll realms use separate world layers.

const TOPDOWN_WORLD := 1 << 0
const PLAYER := 1 << 1
const TOPDOWN_ZONE := 1 << 2
const TOPDOWN_NPC := 1 << 3
const SIDESCROLL_WORLD := 1 << 4
const SIDESCROLL_ZONE := 1 << 5
const VISION_BLOCKER := 1 << 6
const SIDESCROLL_NPC := 1 << 7
