TARGET  = build/rom.bin
CFG     = ../libs/6502.cfg
SRCS    = main.s
OBJS    = $(SRCS:%.s=build/%.o)
MAPFILE = build/output.map

TIMER_LIB = ../libs/timer/build/timer.lib

all: build $(TARGET)

build:
	mkdir -p build

build/%.o: %.s
	ca65 $(ASFLAGS) $< -o $@

$(TARGET): $(OBJS)
	ld65 -C $(CFG) $(OBJS) $(TIMER_LIB) -o $(TARGET) -m $(MAPFILE)

dump: $(TARGET)
	hexdump -C $(TARGET)

clean:
	rm -rf build
