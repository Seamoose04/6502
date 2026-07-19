TARGET  = build/rom.bin
CFG     = ../libs/6502.cfg
SRCS    = main.s
OBJS    = $(SRCS:%.s=build/%.o)
MAPFILE = build/output.map
LCD_LIB = ../libs/lcd/build/lcd.lib
ASFLAGS = -I ../libs/common -I ../libs/lcd

all: build $(TARGET)

build:
	mkdir -p build

build/%.o: %.s
	ca65 $(ASFLAGS) $< -o $@

$(TARGET): $(OBJS)
	ld65 -C $(CFG) $(OBJS) $(LCD_LIB) -o $(TARGET) -m $(MAPFILE)

dump: $(TARGET)
	hexdump -C $(TARGET)

clean:
	rm -rf build
