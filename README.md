# luapp
Pré-processador Lua com operadores compostos (`+=`, `-=`, `*=`, `/=`, `//=`, `%=`, `^=`, `**=`, `..=`) e CLI para imprimir, compilar e executar arquivos `.luapp`.

## Arquivos principais
```text
luapp/
├── luapp                  # CLI em shell
├── luapp.lua              # núcleo do pré-processador (Lua)
├── demo.luapp             # exemplo de uso
└── test_transformations.sh # teste de transformações
```

## Instalação
### 1) Instale o runtime Lua
```bash
# Ubuntu / Debian
sudo apt install lua5.4

# macOS
brew install lua

# Windows (Scoop)
scoop install lua
```

### 2) Deixe o comando `luapp` no PATH
Mantenha `luapp` e `luapp.lua` no mesmo diretório e adicione essa pasta ao PATH do shell.

Exemplo (`~/.bashrc`):
```bash
export PATH="/caminho/para/luapp:$PATH"
```

### 3) Verifique
```bash
luapp version
```

## Uso
```bash
# ajuda
luapp help

# criar template
luapp new meu_script.luapp

# imprimir código Lua gerado
luapp print meu_script.luapp

# executar
luapp run meu_script.luapp

# compilar para arquivo .lua
luapp build meu_script.luapp
luapp build meu_script.luapp -o dist/saida.lua

# validar sintaxe do gerado
luapp check meu_script.luapp
```

## Operadores suportados
```lua
x += 5       -- x = x + (5)
x -= 3       -- x = x - (3)
x *= 2       -- x = x * (2)
x /= 4       -- x = x / (4)
x //= 3      -- x = x // (3)
x %= 7       -- x = x % (7)
x ^= 2       -- x = x ^ (2)
x **= 2      -- x = x ^ (2)
s ..= "!"    -- s = s .. ("!")
t.val += 10  -- t.val = t.val + (10)
```

## Variáveis de ambiente
- `LUAPP_CORE`: caminho para o núcleo (`luapp.lua`)
- `LUA`: binário do interpretador Lua (padrão: `lua5.4`, `lua5.3` ou `lua`)

Exemplo:
```bash
LUA=/usr/bin/lua5.4 LUAPP_CORE=~/tools/luapp.lua luapp run script.luapp
```

## Testes
O repositório inclui um teste simples para validar as transformações de operadores:
```bash
./test_transformations.sh
```
Saída esperada:
```text
PASS: all operator transformations are correct.
```

## Fluxo rápido de contribuição
```bash
# criar branch de trabalho
git switch -c feat/minha-mudanca

# validar antes de enviar
./test_transformations.sh
luapp run demo.luapp

# publicar branch
git push -u origin feat/minha-mudanca
```
