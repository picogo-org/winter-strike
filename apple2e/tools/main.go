// Command tools generates Apple IIe HGR sprite data and coordinates.
package main

import (
	"fmt"
	"os"
	"strings"
)

func read(path string) []byte {
	data, err := os.ReadFile(path)
	if err != nil {
		panic(err)
	}
	return data
}

func write(name string, data []byte) {
	tmp, err := os.CreateTemp("assets", ".tmp-*")
	if err != nil {
		panic(err)
	}
	tmpName := tmp.Name()
	if _, err := tmp.Write(data); err != nil {
		tmp.Close()
		os.Remove(tmpName)
		panic(err)
	}
	if err := tmp.Close(); err != nil {
		os.Remove(tmpName)
		panic(err)
	}
	// CreateTemp makes 0600 files; generated assets should be normally readable.
	if err := os.Chmod(tmpName, 0o644); err != nil {
		os.Remove(tmpName)
		panic(err)
	}
	dest := "assets/" + name
	if err := os.Rename(tmpName, dest); err != nil {
		// Windows os.Rename cannot overwrite an existing destination.
		// Remove it and retry once (loses atomicity on Windows only).
		if _, statErr := os.Stat(dest); statErr != nil {
			os.Remove(tmpName)
			panic(err)
		}
		if rmErr := os.Remove(dest); rmErr != nil {
			os.Remove(tmpName)
			panic(rmErr)
		}
		if err := os.Rename(tmpName, dest); err != nil {
			os.Remove(tmpName)
			panic(err)
		}
	}
}

func main() {
	buildCoords()
	buildSprites()
}

func buildCoords() {
	// Layout tied to draw.asm coord offsets (all must change together):
	//   coords+0   (204 bytes): HGR address low, index = scanline+6
	//   coords+204 (204 bytes): HGR address high
	//   coords+408 (256 bytes): byte column for X (origin=(i+8)&^1, col=origin/7)
	//   coords+664 (256 bytes): scanline for Y (i*192/224)
	//   coords+920 (256 bytes): variant index (col&1)*4+shift, shift=(origin%7)/2
	// Total rows*2+768 = 1176 bytes. Do not reorder sections.
	const rows = 204 // Six clipped rows above and below the 192 visible rows.
	coords := make([]byte, rows*2+768)
	for y := 0; y < 192; y++ {
		address := 0x2000 + (y&7)*0x400 + (y&0x38)*0x10 + (y>>6)*40
		coords[y+6] = byte(address)
		coords[y+6+rows] = byte(address >> 8)
	}
	for i := 0; i < 256; i++ {
		origin := (i + 8) &^ 1
		column := origin / 7
		shift := origin % 7 / 2
		coords[rows*2+i] = byte(column)
		coords[rows*2+512+i] = byte((column&1)*4 + shift)
		coords[rows*2+256+i] = byte(i * 192 / 224)
	}
	write("coords.bin", coords)
}

const spriteCount, spriteStride = 12, 16
const artPlane = spriteCount * spriteStride

var shifts = [...]string{"hgr-0.bin", "hgr-2.bin", "hgr-4.bin", "hgr-6.bin"}

func buildSprites() {
	art := readSpriteArt()

	// Every shift has an even-column and an odd-column edition, each with
	// three byte planes. An odd HGR column starts on an odd pixel, so its
	// edition has an extra pixel of padding to keep screen origins even.
	// Geometry tied to draw.asm plane tables (change both together):
	// 4 sheets (shifts 0,2,4,6) x 6 planes (2 parities x 3 byte planes);
	// plane stride artPlane=192 (12 sprites x 16-byte stride) gives the
	// 192/384/576 offsets in draw.asm plane*_low/high. 32-object/frame
	// budget (jet1+pips5+enemies10+shots6+bullets6+missile1+boss3) bounds
	// dirty-rect lists sized [64] in main.go.
	var sheets [4][]byte
	for i := range sheets {
		sheets[i] = make([]byte, 6*artPlane)
	}
	// Start and end row for each sprite, then one width flag per
	// phase/shift/art combination. Bit 7 marks a three-byte dirty rectangle.
	meta := make([]byte, 10*spriteCount)
	for sprite := 0; sprite < spriteCount; sprite++ {
		start, end := 12, 0
		for y := 0; y < 12; y++ {
			for col := 0; col < 14; col++ {
				pen := art[sprite][y][col]
				if pen == 0 {
					continue
				}
				start, end = min(start, y), max(end, y+1)
				for variant, sheet := range sheets {
					for parity := 0; parity < 2; parity++ {
						pixel := col + variant*2 + parity
						byteColumn := pixel / 7
						pattern := artifactPixel(sprite, pen, pixel, parity)
						i := (parity*3+byteColumn)*artPlane + sprite*spriteStride + y
						sheet[i] |= pattern
						if byteColumn == 2 && pattern != 0 {
							meta[2*spriteCount+(parity*4+variant)*spriteCount+sprite] = 0x80
						}
					}
				}
			}
		}
		if end <= start {
			panic("empty sprite after conversion")
		}
		meta[sprite] = byte(start)
		meta[spriteCount+sprite] = byte(end)
	}
	for i, sheet := range sheets {
		write(shifts[i], sheet)
	}
	write("sprite-meta.bin", meta)
}

func readSpriteArt() [spriteCount][12][14]int {
	var art [spriteCount][12][14]int
	ship := strings.Fields(string(read("assets/ship.txt")))
	if len(ship) != 12 {
		panic("ship must have 12 rows")
	}
	for y, row := range ship {
		if len(row) != 14 {
			panic("ship rows must be 14 pixels wide")
		}
		for x := range 14 {
			if row[x] != row[13-x] || row[x] != '#' && row[x] != '.' {
				panic("ship rows must be symmetrical and use only # and .")
			}
			if row[x] == '#' {
				art[0][y][x] = 1
			}
		}
	}
	// Strip #-comment lines (e.g. the order-contract header in sprites.txt).
	var kept []string
	for _, line := range strings.Split(string(read("assets/sprites.txt")), "\n") {
		if !strings.HasPrefix(line, "#") {
			kept = append(kept, line)
		}
	}
	rows := strings.Fields(strings.Join(kept, "\n"))
	if len(rows) != (spriteCount-1)*12 {
		panic("sprites.txt must contain 11 drawings of 12 rows each")
	}
	for i, row := range rows {
		sprite, y := i/12+1, i%12
		if len(row) != 14 {
			panic(fmt.Sprintf("sprite %d row %d must be 14 pixels wide", sprite, y+1))
		}
		for x := range 14 {
			pen := strings.IndexByte(".123456789ABCDEF", row[x])
			if pen < 0 {
				panic(fmt.Sprintf("invalid pen in sprite %d at row %d, column %d", sprite, y+1, x+1))
			}
			art[sprite][y][x] = pen
		}
	}
	return art
}

func artifactPixel(sprite, pen, col, parity int) byte {
	bit := byte(1 << (col % 7))
	phase := (col + parity) & 1
	switch sprite {
	case 0: // A white, symmetric silhouette with paired HGR pixels.
		return bit
	case 5, 6, 7: // Orange projectiles (art IDs 5=shot, 6=bullet, 7=missile in draw.asm):
		// set artifact colour bit 0x80 with the shifted pixel; keep a dot for single-column shapes.
		if phase == 1 {
			return bit | 0x80
		}
		if col%7 == 6 {
			return bit>>1 | 0x80
		}
		return bit<<1 | 0x80
	case 10, 11: // Green hull pips and dim outlines.
		if phase == 1 {
			return bit
		}
	default: // Blue equipment with white highlights.
		if pen == 5 || phase == 0 {
			return bit | 0x80
		}
	}
	return 0
}
