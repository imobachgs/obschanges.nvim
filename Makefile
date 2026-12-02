# Set OBSCHANGES_PARSER_DIR to a runtime dir containing parser/obschanges.so.
.PHONY: test
test:
	nvim --headless -u NONE -l tests/run.lua $(FILE)
