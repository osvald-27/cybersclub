CC      = gcc
CFLAGS  = -Wall -Wextra -O2 -std=c11
BIN_DIR = bin

INPUT_DIR = demos/01-hardware-input
NET_DIR   = demos/03-networking

BINS = $(BIN_DIR)/read_keyboard \
       $(BIN_DIR)/read_mouse \
       $(BIN_DIR)/read_event \
       $(BIN_DIR)/socket_demo

.PHONY: all clean

all: $(BIN_DIR) $(BINS)
	@echo ""
	@echo "  All Session 4 binaries built in ./$(BIN_DIR)/"
	@echo ""

$(BIN_DIR):
	mkdir -p $(BIN_DIR)

$(BIN_DIR)/read_keyboard: $(INPUT_DIR)/read_keyboard.c
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/read_mouse: $(INPUT_DIR)/read_mouse.c
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/read_event: $(INPUT_DIR)/read_event.c
	$(CC) $(CFLAGS) -o $@ $<

$(BIN_DIR)/socket_demo: $(NET_DIR)/socket_demo.c
	$(CC) $(CFLAGS) -o $@ $<

clean:
	rm -f $(BIN_DIR)/*
