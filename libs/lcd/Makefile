LCD_SRC  = lcd.s
LCD_OBJ  = build/lcd.o
LCD_LIB  = build/lcd.lib
ASFLAGS  = -I ../common

all: build $(LCD_LIB)

build:
	mkdir -p build

$(LCD_OBJ): $(LCD_SRC)
	ca65 $(ASFLAGS) $< -o $@

$(LCD_LIB): $(LCD_OBJ)
	ar65 r $@ $<

clean:
	rm -rf build
