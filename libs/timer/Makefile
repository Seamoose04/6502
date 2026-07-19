TIMER_SRC  = timer.s
TIMER_OBJ  = build/timer.o
TIMER_LIB  = build/timer.lib

all: build $(TIMER_LIB)

build:
	mkdir -p build

$(TIMER_OBJ): $(TIMER_SRC)
	ca65 $(ASFLAGS) $< -o $@

$(TIMER_LIB): $(TIMER_OBJ)
	ar65 r $@ $<

clean:
	rm -rf build
