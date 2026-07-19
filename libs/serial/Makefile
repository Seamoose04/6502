SERIAL_SRC  = serial.s
SERIAL_OBJ  = build/serial.o
SERIAL_LIB  = build/serial.lib

all: build $(SERIAL_LIB)

build:
	mkdir -p build

$(SERIAL_OBJ): $(SERIAL_SRC)
	ca65 $(ASFLAGS) $< -o $@

$(SERIAL_LIB): $(SERIAL_OBJ)
	ar65 r $@ $<

clean:
	rm -rf build
