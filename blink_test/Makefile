# ============================================================
# CONFIGURATION VARIABLES
# These are Makefile variables (ALL CAPS by convention).
# They let you reuse values without hardcoding paths everywhere.
# Change these to rename outputs, add sources, or adjust configs.
# ============================================================

TARGET   = build/rom.bin          # final output binary
CFG      = ../6502.cfg    # ld65 linker configuration file
SRCS     = main.s         # list of assembly source files
OBJS     = $(SRCS:%.s=build/%.o)  # convert .s → build/.o
MAPFILE  = build/output.map       # linker map file (optional but useful)

# ============================================================
# DEFAULT BUILD TARGET
# "all" is what Make runs when you simply type: make
# It ensures the build directory exists and then builds the target.
# ============================================================

all: build $(TARGET)

# Create the build directory if it doesn't already exist
build:
	mkdir -p build

# ============================================================
# ASSEMBLY RULE (pattern rule)
# This tells Make how to turn any *.s file into build/*.o.
# $< = first prereq (the .s file), $@ = output file.
# ============================================================

build/%.o: %.s
	ca65 $< -o $@

# ============================================================
# LINKING RULE
# Combines all object files into the final program.
# Make will rerun this only if any .o changes.
# Produces a map file for debugging.
# ============================================================

$(TARGET): $(OBJS)
	ld65 -C $(CFG) $(OBJS) -o $(TARGET) -m $(MAPFILE)

# ============================================================
# OPTIONAL HEXDUMP TARGET
# Lets you run: make dump
# This builds the program (if needed) and then prints a hex dump.
# ============================================================

dump: $(TARGET)
	hexdump -C $(TARGET)

# ============================================================
# CLEAN TARGET
# Removes build artifacts so you can rebuild from scratch.
# A standard part of Makefiles, though not strictly required.
# ============================================================

clean:
	rm -rf build $(TARGET)

