#!/usr/bin/env lua

local function eprint(msg)
  io.stderr:write(tostring(msg), "\n")
end

local function read_file(path)
  local f, err = io.open(path, "rb")
  if not f then
    return nil, err
  end
  local data = f:read("*a")
  f:close()
  return data
end

local function write_file(path, content)
  local f, err = io.open(path, "wb")
  if not f then
    return nil, err
  end
  f:write(content)
  f:close()
  return true
end

local operators = {
  { token = "**=", op = "^" },
  { token = "//=", op = "//" },
  { token = "..=", op = ".." },
  { token = "+=", op = "+" },
  { token = "-=", op = "-" },
  { token = "*=", op = "*" },
  { token = "/=", op = "/" },
  { token = "%=", op = "%" },
  { token = "^=", op = "^" },
}

local escaped_tokens = {}
for _, item in ipairs(operators) do
  escaped_tokens[item.token] = item.token:gsub("([%^%$%(%)%%%.%[%]%*%+%-%?])", "%%%1")
end

local function split_code_comment(line)
  local i = 1
  local n = #line
  local in_single = false
  local in_double = false
  local escaped = false

  while i <= n do
    local c = line:sub(i, i)
    local next_two = line:sub(i, i + 1)

    if escaped then
      escaped = false
    elseif in_single then
      if c == "\\" then
        escaped = true
      elseif c == "'" then
        in_single = false
      end
    elseif in_double then
      if c == "\\" then
        escaped = true
      elseif c == '"' then
        in_double = false
      end
    else
      if next_two == "--" then
        return line:sub(1, i - 1), line:sub(i)
      elseif c == "'" then
        in_single = true
      elseif c == '"' then
        in_double = true
      end
    end
    i = i + 1
  end

  return line, ""
end

local function transform_code_line(code)
  for _, item in ipairs(operators) do
    local lhs, rhs = code:match("^([%s]*[_%a][_%w%.]*)%s*" .. escaped_tokens[item.token] .. "%s*(.-)%s*$")
    if lhs and rhs and rhs ~= "" then
      return string.format("%s = %s %s (%s)", lhs, lhs, item.op, rhs)
    end
  end
  return code
end

local function preprocess(source)
  local out = {}

  if source:sub(-1) ~= "\n" then
    source = source .. "\n"
  end

  for line in source:gmatch("([^\n]*)\n") do
    local code, comment = split_code_comment(line)
    local transformed = transform_code_line(code)
    out[#out + 1] = transformed .. comment
  end

  return table.concat(out, "\n")
end

local function usage()
  eprint("Uso: lua luapp.lua <arquivo.luapp> [-o saida.lua] [-r [args...]]")
end

local input = arg[1]
if not input or input == "" then
  usage()
  os.exit(1)
end

local run_mode = false
local out_file = nil
local run_args = {}

local i = 2
while i <= #arg do
  local a = arg[i]
  if a == "-o" then
    i = i + 1
    out_file = arg[i]
    if not out_file or out_file == "" then
      eprint("Erro: faltou caminho após -o")
      os.exit(1)
    end
  elseif a == "-r" then
    run_mode = true
    for j = i + 1, #arg do
      run_args[#run_args + 1] = arg[j]
    end
    break
  else
    eprint("Flag desconhecida: " .. tostring(a))
    usage()
    os.exit(1)
  end
  i = i + 1
end

local src, read_err = read_file(input)
if not src then
  eprint("Erro ao ler arquivo: " .. tostring(read_err))
  os.exit(1)
end

local generated = preprocess(src)

if out_file then
  local ok, write_err = write_file(out_file, generated)
  if not ok then
    eprint("Erro ao escrever saída: " .. tostring(write_err))
    os.exit(1)
  end
end

if run_mode then
  _G.arg = run_args
  local fn, load_err = load(generated, "@" .. input, "t", _G)
  if not fn then
    eprint(load_err)
    os.exit(1)
  end
  local ok, runtime_err = pcall(fn)
  if not ok then
    eprint(runtime_err)
    os.exit(1)
  end
elseif not out_file then
  io.write(generated)
end