local ls = require("luasnip")
local s, t, i = ls.snippet, ls.text_node, ls.insert_node

local function lines(str)
	return vim.split(str, "\n", { plain = true })
end

-- Recipe lines start with <T>, which becomes a real tab below.
-- @@TARGET@@ becomes the editable project name.
local body = [=[
CC       := gcc
CXX      := g++
CFLAGS   := -Wall -O2
CXXFLAGS := -Wall -O2 -std=c++11
TARGET   := @@TARGET@@
OBJ_DIR  := obj

SRCS := $(shell find . -type f \( -name '*.c' -o -name '*.cpp' \) \
        -not -path './obj/*' -not -path './.git/*')

OBJS := $(patsubst ./%,$(OBJ_DIR)/%.o,$(basename $(SRCS)))

.DEFAULT_GOAL := all

all: $(TARGET)

$(TARGET): $(OBJS)
<T>$(CXX) $^ -o $@

$(OBJ_DIR)/%.o: %.c
<T>@mkdir -p $(dir $@)
<T>$(CC) $(CFLAGS) -c $< -o $@

$(OBJ_DIR)/%.o: %.cpp
<T>@mkdir -p $(dir $@)
<T>$(CXX) $(CXXFLAGS) -c $< -o $@

clean:
<T>rm -rf $(OBJ_DIR) $(TARGET)

.PHONY: all clean
]=]

body = (body:gsub("\n<T>", "\n\t"))
local before, after = body:match("^(.-)@@TARGET@@(.*)$")

return {
	s({ trig = "make", dscr = "default ass C project Makefile" }, {
		t(lines(before)),
		i(1, "PROJECT_NAME"),
		t(lines(after)),
		i(0),
	}),
}
