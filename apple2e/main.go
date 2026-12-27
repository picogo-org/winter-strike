package main

import (
	"pro"
	"raw"
)

const (
	enemyCount  = 10
	shotCount   = 6
	bulletCount = 6
	routeEnd    = (levelHeight - levelOpeningRows) * 16
	// levelHeight and levelOpeningRows must match height/opening_rows in level.yaml.
	levelHeight, levelOpeningRows = 354, 14
	bossHull                      = 24
	bossApproach                  = 176 // Travel units before routeEnd when the boss starts attacking.
	// Boss-appear threshold is routeEnd-bossApproach = $1540-$B0 = $1490. The same
	// literal $1490 (travel high $14, low $90) is repeated in draw.asm and
	// shots.asm, which cannot reference this Go constant; change all three
	// together (grep for 1490 / bossApproach). updateTarget below is the Go side.
	// Half the NES/PCE/SNES values (65/8): this port ticks gameplay timers
	// every VBlank frame, and enemies.asm uses the matching halved fire
	// clock (20/51 there vs enemyFireAt/enemyFireCycle 40/102 in the others).
	// Verified adequate: hitImmunity=32 here vs 65 in the other ports is
	// the same halving; shotDelay=4 is this port's own fire cadence cap.
	hitImmunity = 32
	// Dirty-rect budget: 1 jet + 5 pips + enemyCount + shotCount + bulletCount + 1 missile + 3 boss = 32, fits [64] lists (2x headroom). Compile-time guard below fails if counts outgrow 64.
	shotDelay = 4
)

var (
	enemyKind, enemyX, enemyY, enemyClock [10]uint8
	shotX, shotY                          [6]uint8
	bulletX, bulletY                      [6]uint8
	missileX, missileY                    uint8
	jetX, jetY, hull, immunity, fireDelay uint8
	bossHP, bossClock                     uint8
	frame                                 uint8
	travel                                uint16
)

//picogo:embed "assets/route.bin"
var route = []byte{}

var routeOffset uint16

func main() {
	raw.Store80Off = 0
	pro.InitSound()
	title()
	for {
		waitForLaunch()
		startMission()
		pro.RestartMidi()
		waitFrame()
		for hull != 0 && travel < routeEnd {
			flipPage()
			tickMusic()
			framePhase = 0
			frame++
			moveJet(readControls())
			advanceRoute()
			updateEnemies()
			watchFrame()
			updateTarget()
			updateShots()
			updateHostileFire()
			watchFrame()
			drawFrame()
			finishFrame()
		}
		debrief()
	}
}

func title() {
	textMode()
	message(5, 0)
	message(7, 1)
	message(12, 2)
	message(15, 3)
	message(17, 4)
	message(22, 5)
}

func waitForLaunch() {
	for {
		key := readKey()
		waitFrame()
		tickMusic()
		if key == 13 || key == 90 || key == 32 {
			return
		}
	}
}

func startMission() {
	movement = 0
	autofire = 0x10
	fireKeyHeld = false
	frame, travel, routeOffset = 0, 0, 0
	jetX, jetY, hull = 128, 186, 5
	immunity, fireDelay = 0, 0
	bossHP, bossClock = bossHull, 0
	missileY = 0

	var i uint8
	for i = range enemyCount {
		enemyKind[i] = 0
	}
	for i = range shotCount {
		shotY[i] = 0
	}
	for i = range bulletCount {
		bulletY[i] = 0
	}
	hgrMode()
}

func debrief() {
	textMode()
	message(6, 6)
	if hull == 0 {
		message(12, 7)
	} else if bossHP == 0 {
		message(12, 8)
		message(15, 9)
	} else {
		message(12, 10)
		message(15, 11)
	}
	message(21, 12)
}

func advanceRoute() {
	travel++
	if travel&15 != 1 {
		return
	}
	for {
		// Route records are 4 bytes; never read past the embedded route.bin.
		if routeOffset+3 >= uint16(len(route)) {
			return
		}
		if !(uint8(travel) == route[routeOffset] && uint8(travel>>8) == route[routeOffset+1]) {
			break
		}
		addEnemy(route[routeOffset+3], route[routeOffset+2])
		routeOffset += 4
	}
}

func addEnemy(kind uint8, x uint8) {
	var i uint8
	for i = range enemyCount {
		if enemyKind[i] == 0 {
			enemyKind[i] = kind
			enemyX[i] = x
			enemyY[i] = 1
			enemyClock[i] = 0
			return
		}
	}
}

func moveJet(pad uint8) {
	if pad&1 != 0 && jetY > 18 {
		jetY -= 4
	}
	if pad&2 != 0 && jetX < 238 {
		jetX += 2
	}
	if pad&4 != 0 && jetY < 206 {
		jetY += 4
	}
	if pad&8 != 0 && jetX > 16 {
		jetX -= 2
	}
	if immunity > 0 {
		immunity--
	}
	if fireDelay > 0 {
		fireDelay--
	}
	if pad&0x10 != 0 && fireDelay == 0 {
		var i uint8
		for i = range shotCount {
			if shotY[i] == 0 {
				shotX[i] = jetX
				shotY[i] = jetY - 8
				fireDelay = shotDelay
				return
			}
		}
	}
}

//picogo:asm "enemies.asm"
func updateEnemies() {}

func updateTarget() {
	if travel >= routeEnd-bossApproach && bossHP != 0 {
		bossClock++
		if bossClock == 21 {
			addBullet(104, 55)
			addBullet(152, 55)
			bossClock = 0
		}
	}
}

func addBullet(x uint8, y uint8) {
	var i uint8
	for i = range bulletCount {
		if bulletY[i] == 0 {
			bulletX[i], bulletY[i] = x, y
			return
		}
	}
}

//picogo:asm "near.asm"
func near(a uint8, b uint8, radius uint8) (yes bool) { return }

//picogo:asm "shots.asm"
func updateShots() {}

func updateHostileFire() {
	var i uint8
	for i = range bulletCount {
		y := bulletY[i]
		if y == 0 {
			continue
		}
		y += 6
		bulletY[i] = y
		if y >= 224 {
			bulletY[i] = 0
		} else if near(y, jetY, 9) && near(bulletX[i], jetX, 8) {
			bulletY[i] = 0
			if immunity == 0 {
				hull--
				immunity = hitImmunity
			}
		}
	}
	if missileY != 0 && hull != 0 {
		if near(missileX, jetX, 7) && near(missileY, jetY, 7) {
			// A lock survives gunfire hit protection and cannot be outrun.
			missileY = 0
			hull--
			immunity = hitImmunity
		} else {
			missileX = home(missileX, jetX)
			missileY = home(missileY, jetY)
		}
	}
}

func home(position uint8, target uint8) uint8 {
	if near(position, target, 11) {
		return target
	}
	if position < target {
		return position + 9
	}
	return position - 9
}

// $C019 has bit 7 clear during vertical blank on Apple IIe.

var verticalBlank uint8 //picogo:sfr 0xC019

//picogo:embed "assets/coords.bin"
var coords = []byte{}

//picogo:embed "assets/hgr-0.bin"
var art0 = []byte{}

//picogo:embed "assets/hgr-2.bin"
var art2 = []byte{}

//picogo:embed "assets/hgr-4.bin"
var art4 = []byte{}

//picogo:embed "assets/hgr-6.bin"
var art6 = []byte{}

//picogo:embed "assets/sprite-meta.bin"
var spriteMeta = []byte{}

//picogo:embed "assets/messages.bin"
var messages = []byte{}

const (
	keyFire     = 90 // 'Z' (also toggles autofire with Space below)
	keySpace    = 32
	keyUp       = 87 // 'W'; 11 is Ctrl-K (Apple IIe up arrow equivalent)
	keyUpAlt    = 11
	keyRight    = 68 // 'D'; 21 is Ctrl-U
	keyRightAlt = 21
	keyDown     = 83 // 'S'; 10 is Ctrl-J
	keyDownAlt  = 10
	keyLeft     = 65 // 'A'; 8 is Ctrl-H
	keyLeftAlt  = 8
)

var _ [64 - (1 + 5 + enemyCount + shotCount + bulletCount + 1 + 3)]struct{}

var (
	page, direction, movement, autofire uint8
	fireKeyHeld                         bool
	oldCount                            [2]uint8
	oldX, oldY, oldLen                  [64]uint8 // 32-object/frame budget (jet 1 + pips 5 + enemies 10 + shots 6 + bullets 6 + missile 1 + boss 3), x2 headroom; see draw.asm dirty-rect lists.
	framePhase                          uint8
)

//picogo:asm "video.asm"
func hgrMode() {}

//picogo:asm "text.asm"
func textMode() {}

//picogo:asm "message.asm"
func message(row uint8, line uint8) {}

//picogo:asm "draw.asm"
func drawFrame() {}

//picogo:asm "flip.asm"
func flipPage() {}

//picogo:asm "wait.asm"
func waitFrame() {}

//picogo:asm "key.asm"
func readKey() (key uint8) { return }

func readControls() uint8 {
	key := readKey()
	// Toggle autofire on the key-down edge only; holding the key must not
	// flip it every frame.
	fireDown := key == keyFire || key == keySpace
	if fireDown && !fireKeyHeld {
		autofire ^= 0x10
	}
	fireKeyHeld = fireDown
	if key == keyUp || key == keyUpAlt {
		direction, movement = 1, 3
	}
	if key == keyRight || key == keyRightAlt {
		direction, movement = 2, 3
	}
	if key == keyDown || key == keyDownAlt {
		direction, movement = 4, 3
	}
	if key == keyLeft || key == keyLeftAlt {
		direction, movement = 8, 3
	}
	if movement == 0 {
		return autofire
	}
	movement--
	return direction | autofire
}

//picogo:asm "watch.asm"
func watchFrame() {}

//picogo:asm "finish.asm"
func finishFrame() {}

//picogo:embed "assets/winter.ay"
var winterScore = []byte{}

func tickMusic() {
	pro.TickMidi(winterScore)
}
