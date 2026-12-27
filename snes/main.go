package main

import (
	"pro"
	"raw"
)

const (
	radar = 4 + iota
	sam
	gun
	plane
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
	hitImmunity                   = 65
	shotDelay                     = 8
	enemyFireAt, enemyFireCycle   = 40, 102
)

var (
	enemyKind, enemyX, enemyY, enemyClock [10]uint8
	shotX, shotY                          [6]uint8
	bulletX, bulletY                      [6]uint8
	missileX, missileY                    uint8
	jetX, jetY, hull, immunity, fireDelay uint8
	bossHP, bossClock                     uint8
	frame, scroll, rowPending             uint8
	travel                                uint16
)

//picogo:embed "assets/route.bin"
var route = []byte{}

func main() {
	initVideo()
	loadGraphics()
	pro.InitSound()
	pro.PlayMidi(spcData)
	title()
	for {
		waitForLaunch()
		startMission()
		pro.RestartMidi()
		for hull != 0 && travel < routeEnd {
			rowPending = 0
			frame++
			moveJet(readPad())
			advanceRoute()
			updateEnemies()
			updateShots()
			updateHostileFire()
			stageSprites()
			commitFrame()
		}
		debrief()
	}
}

func title() {
	blankScreen()
	message(5, 0)
	message(7, 1)
	message(12, 2)
	message(15, 3)
	message(17, 4)
	message(22, 5)
	showMenu()
}

func waitForLaunch() {
	for readPad()&0xB0 != 0 {
		waitBlank()
	}
	for readPad()&0xB0 == 0 {
		waitBlank()
	}
}

func startMission() {
	blankScreen()
	frame, scroll, rowPending, travel = 0, 0, 0, 0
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

	for i = range 28 {
		groundRow(uint16(27-i), i)
		flushRow()
	}
	stageSprites()
	commitFrame()
	raw.TM = 0x11
	raw.INIDISP = 0x0F
}

func debrief() {
	blankScreen()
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
	showMenu()
}

//picogo:asm "terrain.asm"
func groundRow(half uint16, row uint8) {}

func advanceRoute() {
	if frame&1 != 0 {
		return
	}
	travel++
	scroll--
	// Stream into the hidden portion of the tilemap ring before it is displayed.
	if travel&7 == 1 {
		half := 28 + (travel >> 3)
		groundRow(half, scroll>>3)
		if half&1 == 0 {
			spawnRow(half >> 1)
		}
	}
}

//picogo:asm "spawn.asm"
func spawnRow(row uint16) {}

func moveJet(pad uint8) {
	if pad&1 != 0 && jetY > 18 {
		jetY -= 2
	}
	if pad&2 != 0 && jetX < 238 {
		jetX += 2
	}
	if pad&4 != 0 && jetY < 208 {
		jetY += 2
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
	if pad&0xB0 != 0 && fireDelay == 0 { // pad.asm: A=$80, B=$20, Start=$10; any fires.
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

func updateEnemies() {
	var i uint8
	for i = range enemyCount {
		kind := enemyKind[i]
		if kind == 0 {
			continue
		}
		if frame&1 == 0 || kind == plane {
			enemyY[i]++
		}
		y := enemyY[i]
		if y >= 224 {
			enemyKind[i] = 0
			continue
		}
		if kind == plane && frame&3 == 0 {
			if enemyX[i] < 128 {
				enemyX[i]++
			} else {
				enemyX[i]--
			}
		}
		enemyClock[i]++
		x := enemyX[i]
		if kind == sam && frame&1 == 0 && y == 76 && missileY == 0 && radarOnline(y) {
			missileX, missileY = x, y
		}
		if kind == gun || kind == plane {
			if enemyClock[i] == enemyFireAt {
				addBullet(x, y)
			}
			if enemyClock[i] == enemyFireCycle {
				enemyClock[i] = 0
			}
		}
	}
	if travel >= routeEnd-bossApproach && bossHP != 0 {
		bossClock++
		if bossClock == 42 {
			addBullet(104, 55)
			addBullet(152, 55)
			bossClock = 0
		}
	}
}

// A radar on the same map row controls that row's launchers.
// An earlier sprite slot may have moved one pixel before the radar updates.
func radarOnline(y uint8) bool {
	var i uint8
	for i = range enemyCount {
		if enemyKind[i] == radar && near(enemyY[i], y, 3) {
			return true
		}
	}
	return false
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

// near.asm is exclusive (|a-b| < radius); callers pass inclusive tolerance+1
// (radar ±2→3, bullet ±8/±7→9/8, missile lock/home ±6→7).
//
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
		y += 3
		bulletY[i] = y
		if y > 223 {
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
	if near(position, target, 7) {
		return target
	}
	if position < target {
		return position + 5
	}
	return position - 5
}

//picogo:asm "sprites.asm"
func stageSprites() {}

//picogo:embed "assets/messages.bin"
var messages = []byte{}

var tileRow [32]uint8
var pendingRow uint8

//picogo:asm "boot.asm"
func initVideo() {}

//picogo:asm "blank.asm"
func blankScreen() {}

//picogo:asm "sync.asm"
func waitBlank() {}

//picogo:asm "commit.asm"
func commitFrame() {}

//picogo:asm "row.asm"
func flushRow() {}

//picogo:asm "pad.asm"
func readPad() (buttons uint8) { return }

//picogo:asm "message.asm"
func message(row uint8, line uint8) {}

func showMenu() {
	waitBlank()
	raw.BG1HOFS = 0
	raw.BG1HOFS = 0
	raw.BG1VOFS = 0
	raw.BG1VOFS = 0
	raw.TM = 1
	raw.INIDISP = 0x0F
}

//picogo:embed "assets/background.chr"
var background = []byte{}

//picogo:embed "assets/objects.chr"
var objects = []byte{}

//picogo:embed "assets/palette.bin"
var palette = []byte{}

//picogo:embed "assets/winter-spc-data.bin"
var spcData = []byte{}

func loadGraphics() {
	// VRAM uploads below stride by 2 bytes (low/high) with uint16 indices;
	// odd-length or >64KiB assets would read past the end / wrap. Palette
	// upload below indexes palette[0..63] unconditionally. Fail the load
	// (blank screen) rather than corrupting VRAM on a malformed asset —
	// build scripts regenerate these blobs, so a mismatch means a broken
	// converter run; lengths are exact for well-formed assets.
	if len(background)%2 != 0 || len(objects)%2 != 0 ||
		len(background) > 0xFFFF || len(objects) > 0xFFFF ||
		len(palette) < 64 {
		return
	}
	waitBlank() // guard: don't rely on caller INIDISP state for VMDATA writes
	raw.VMAIN = 0x80
	raw.VMADDL = 0
	raw.VMADDH = 0x10
	var i uint16
	for i = 0; i < uint16(len(background)); i += 2 {
		raw.VMDATAL = background[i]
		raw.VMDATAH = background[i+1]
	}
	raw.VMADDL = 0
	raw.VMADDH = 0
	for i = 0; i < uint16(len(objects)); i += 2 {
		raw.VMDATAL = objects[i]
		raw.VMDATAH = objects[i+1]
	}
	raw.CGADD = 0
	for i = 0; i < 32; i++ {
		raw.CGDATA = palette[i]
	}
	// message.asm selects BG palette 1 and glyphs use pen 1.
	raw.CGADD = 17
	raw.CGDATA = 0xFF
	raw.CGDATA = 0x7F
	raw.CGADD = 128 // OBJ palette 0
	for i = 32; i < 64; i++ {
		raw.CGDATA = palette[i]
	}
}
