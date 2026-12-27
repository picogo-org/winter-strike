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
	frame, scroll, nametable, rowPending  uint8
	travel                                uint16
)

// WARNING: //picogo:embed (not go:embed) only fills these slices when
// packed by picogo via tools/build.sh (or build.bat) after generating
// the assets. A plain `go build` here silently succeeds but produces a
// hollow binary with empty route/messages/score/palette. Always build
// with tools/build.sh (or build.bat). This warning applies to every
// //picogo:embed declaration below.
//
//picogo:embed "assets/route.bin"
var route = []byte{}

func main() {
	pro.InitSound()
	initVideo()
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
			tickMusic()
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
	tickMusic()
	showMenu()
}

func waitForLaunch() {
	// readPad is sampled twice (wait-for-release, then wait-for-press);
	// a press landing between the two polls is simply seen next frame,
	// so the double-read race is benign (at most one frame of latency).
	for readPad()&0x90 != 0 {
		waitBlank()
		tickMusic()
	}
	for readPad()&0x90 == 0 {
		waitBlank()
		tickMusic()
	}
}

func startMission() {
	blankScreen()
	// The boot upload writes $3F10 last, which mirrors the backdrop at $3F00.
	setMessageColors(palette[16], palette[1])
	frame, scroll, nametable, rowPending, travel = 0, 0, 0, 0, 0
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
	groundRow(0, 28)
	flushRow()
	groundRow(0, 29)
	flushRow()
	stageSprites()
	commitFrame()
	raw.PPUMASK = 0x1E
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
	tickMusic()
	showMenu()
}

//picogo:asm "terrain.asm"
func groundRow(half uint16, row uint8) {}

func advanceRoute() {
	if frame&1 != 0 {
		return
	}
	travel++
	if scroll == 0 {
		scroll = 240
		nametable ^= 2
	}
	scroll--
	// Stream into the hidden portion of the nametable ring before it is displayed.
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
		x := enemyX[i]
		// Intentional exact-frame gate: a SAM launches only on the frame it
		// reaches y=76, so destroying its radar before that frame prevents
		// the launch entirely (radarOnline checked at that moment).
		if kind == sam && frame&1 == 0 && y == 76 && missileY == 0 && radarOnline(y) {
			missileX, missileY = x, y
		}
		// enemyClock is only used by guns/planes below, so only they advance it.
		if kind == gun || kind == plane {
			enemyClock[i]++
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
// near() is inclusive (near.asm): |enemyY-y| <= 2 counts as the same row.
// An earlier sprite slot may have moved one pixel before the radar updates.
func radarOnline(y uint8) bool {
	var i uint8
	for i = range enemyCount {
		if enemyKind[i] == radar && near(enemyY[i], y, 2) {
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
		} else if near(y, jetY, 8) && near(bulletX[i], jetX, 7) {
			bulletY[i] = 0
			if immunity == 0 {
				hull--
				immunity = hitImmunity
			}
		}
	}
	if missileY != 0 && hull != 0 {
		if near(missileX, jetX, 6) && near(missileY, jetY, 6) {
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
	if near(position, target, 6) {
		return target
	}
	if position < target {
		return position + 5
	}
	return position - 5
}

//picogo:asm "sprites.asm"
func stageSprites() {}

// Plain `go build` leaves this empty; build via tools/build.sh (see route above).
//
//picogo:embed "assets/messages.bin"
var messages = []byte{}

// Plain `go build` leaves this empty; build via tools/build.sh (see route above).
//
//picogo:embed "assets/winter.apu"
var score = []byte{}

// Plain `go build` leaves this empty; build via tools/build.sh (see route above).
//
//picogo:embed "assets/palette.bin"
var palette = []byte{}

var tileRow [32]uint8
var attributeShadow [128]uint8
var pendingAttribute uint8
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

func tickMusic() {
	pro.TickMidi(score)
}

func showMenu() {
	waitBlank()
	setMessageColors(0x0F, 0x30)
	raw.PPUCTRL = 0x10
	raw.PPUSCROLL = 0
	raw.PPUSCROLL = 0
	raw.PPUMASK = 0x0A
}

// Text uses pen 1 of background palette 0 on both message screens.
// Set these colors with rendering disabled before applying the scroll.
func setMessageColors(backdrop, ink uint8) {
	raw.PPUADDR = 0x3F
	raw.PPUADDR = 0
	raw.PPUDATA = backdrop
	raw.PPUDATA = ink
	raw.PPUADDR = 0x3F
	raw.PPUADDR = 0
	raw.PPUADDR = 0
	raw.PPUADDR = 0
}
