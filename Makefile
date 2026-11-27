CC = gcc
CPPFLAGS += -Iinclude -D_POSIX_C_SOURCE=200809L
CFLAGS += -std=c11 -O2 -Wall -Wextra -Wpedantic
OPENSSL_FLAGS = $(shell pkg-config --cflags --libs openssl)
CURL_FLAGS = $(shell pkg-config --cflags --libs libcurl)
JSON_FLAGS = $(shell pkg-config --cflags --libs json-c)
GTK_FLAGS = $(shell pkg-config --cflags --libs gtk4)
CORE = src/crypto.c src/vault.c src/totp.c
ifeq ($(OS),Windows_NT)
EXE = .exe
GUI_LDFLAGS = -mwindows
endif
.PHONY: all test clean
all: SecureVaultX$(EXE)
SecureVaultX$(EXE): src/main.c src/generator.c src/breach.c src/cloud.c $(CORE) include/vault.h include/crypto.h include/generator.h include/breach.h include/motion.h include/liquid.h include/cloud.h
	$(CC) $(CPPFLAGS) $(CFLAGS) src/main.c src/generator.c src/breach.c src/cloud.c $(CORE) -o $@ $(GTK_FLAGS) $(OPENSSL_FLAGS) $(CURL_FLAGS) $(JSON_FLAGS) -lm $(GUI_LDFLAGS)
test_vault$(EXE): tests/test_vault.c $(CORE) include/vault.h include/crypto.h
	$(CC) $(CPPFLAGS) $(CFLAGS) tests/test_vault.c $(CORE) -o $@ $(OPENSSL_FLAGS)
test_generator$(EXE): tests/test_generator.c src/generator.c include/generator.h
	$(CC) $(CPPFLAGS) $(CFLAGS) tests/test_generator.c src/generator.c -o $@ $(OPENSSL_FLAGS)
test_v33$(EXE): tests/test_v33.c $(CORE) include/vault.h include/crypto.h
	$(CC) $(CPPFLAGS) $(CFLAGS) tests/test_v33.c $(CORE) -o $@ $(OPENSSL_FLAGS)
test_v40$(EXE): tests/test_v40.c src/breach.c $(CORE) include/breach.h include/vault.h
	$(CC) $(CPPFLAGS) $(CFLAGS) tests/test_v40.c src/breach.c $(CORE) -o $@ $(OPENSSL_FLAGS) $(CURL_FLAGS)
test_motion$(EXE): tests/test_motion.c include/motion.h include/liquid.h
	$(CC) $(CPPFLAGS) $(CFLAGS) tests/test_motion.c -o $@ -lm
test_v47$(EXE): tests/test_v47.c $(CORE) include/vault.h
	$(CC) $(CPPFLAGS) $(CFLAGS) tests/test_v47.c $(CORE) -o $@ $(OPENSSL_FLAGS)
test_cloud$(EXE): tests/test_cloud.c src/cloud.c $(CORE) include/cloud.h
	$(CC) $(CPPFLAGS) $(CFLAGS) tests/test_cloud.c src/cloud.c $(CORE) -o $@ $(OPENSSL_FLAGS) $(CURL_FLAGS) $(JSON_FLAGS)
test: test_cloud$(EXE) test_v47$(EXE) test_motion$(EXE) test_vault$(EXE) test_generator$(EXE) test_v33$(EXE) test_v40$(EXE)
	@mkdir -p test-run
	cd test-run && ../test_vault$(EXE)
	./test_generator$(EXE)
	./test_motion$(EXE)
	cd test-run && ../test_v33$(EXE)
	cd test-run && ../test_v40$(EXE)
	cd test-run && ../test_v47$(EXE)
	cd test-run && ../test_cloud$(EXE)
clean:
	rm -f test_cloud test_cloud.exe test_v47 test_v47.exe test_motion test_motion.exe test_v40 test_v40.exe test_v33 test_v33.exe test_generator test_generator.exe SecureVaultX SecureVaultX.exe test_vault test_vault.exe SecureVaultX-cli SecureVaultX-cli.exe
.PHONY: cli
cli: SecureVaultX-cli$(EXE)
SecureVaultX-cli$(EXE): src/cli.c $(CORE) include/vault.h include/crypto.h
	$(CC) $(CPPFLAGS) $(CFLAGS) src/cli.c $(CORE) -o $@ $(OPENSSL_FLAGS)
