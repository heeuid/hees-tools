# kickstart.nvim + 마우스 메뉴 + NES

[nvim-lua/kickstart.nvim](https://github.com/nvim-lua/kickstart.nvim)을 그대로 설치하고, kickstart에 없는 기능만 플러그인으로 더합니다.

- kickstart가 가진 기능은 kickstart 것을 씁니다: 탐색기(`kickstart.plugins.neo-tree`), 디버거(`kickstart.plugins.debug`), LSP/검색/git 키.
- 더하는 것: 우클릭 메뉴, 클릭 가능한 버퍼 탭·거터, 커밋·브랜치·태그와 비교(gitsigns), AI(Claude / Codex / Gemini: 다음 편집 제안, LSP 정보를 곁들인 코드 분석, 요청 기록 뷰어), Catppuccin Latte 색상 테마.
- LSP는 C/C++, Rust, Python, Lua, Markdown, TOML, JSON, YAML, Bash가 켜집니다(kickstart의 서버 목록을 켜는 방식).
- 설치가 끝나면 그냥 `nvim`으로 실행합니다. 설정은 Neovim 기본 경로에, 실행 파일은 PATH 맨 앞에 들어갑니다.
- 기존 설정(예: LazyVim)은 덮어쓰지 않고 `*.bak-<시각>`으로 옮겨 둡니다. 다른 곳에 설치된 Neovim 파일은 건드리지 않습니다.

kickstart 최신판은 플러그인 관리자로 `vim.pack`을 쓰므로 **Neovim 0.12 이상**이 필요합니다.

## 스크립트

모든 스크립트는 Windows(`.ps1`)용과 Linux/macOS(`.sh`)용이 따로 있고 기능이 같습니다.

| 대상 | Windows | Linux/macOS | 하는 일 |
|---|---|---|---|
| Neovim | `nvim-version.ps1` | `nvim-version.sh` | 설치·업데이트·버전 교체 |
| kickstart.nvim | `kickstart.ps1` | `kickstart.sh` | 설치·업데이트·상태 |
| 이 저장소의 플러그인 | `plugins.ps1` | `plugins.sh` | 설치·업데이트·제거·상태 |
| 전체 | `install.ps1` / `update.ps1` | `install.sh` / `update.sh` | 위 셋을 차례로 |
| (선택) 실행 | `bin\nvk.cmd` | `bin/nvk` | `-AppName`/`--app`으로 나란히 설치했을 때만 필요 |

### 처음 설치

```powershell
# Windows
.\install.ps1 -NerdFont -Yes   # -Yes: 없는 도구를 winget으로 설치
nvim                           # 새 터미널에서
```

```bash
# Linux/macOS
./install.sh --nerd-font --yes   # --yes: apt/dnf/pacman/brew로 설치
nvim
```

- **tree-sitter CLI**: kickstart의 nvim-treesitter가 문법 파서를 컴파일할 때 씁니다(없으면 문법 색칠이 동작하지 않음). C 컴파일러도 필요합니다.
  없으면 설치 스크립트가 옵션과 상관없이 직접 설치합니다. sudo나 패키지 매니저는 쓰지 않습니다.
  1. GitHub 공식 실행 파일(Linux/macOS `~/.local/bin`, Windows `%LOCALAPPDATA%\Programs\tree-sitter` + 사용자 PATH). 실제로 실행될 때만 씁니다.
     Linux 실행 파일은 glibc 2.39 이상(Ubuntu 24.04+)이 필요합니다.
  2. 그게 안 되면 `cargo install --locked tree-sitter-cli`(소스 빌드, 어느 배포판이든 동작, 몇 분).
  apt 패키지는 없거나 오래된 배포판이 많고, npm 패키지는 1번과 같은 실행 파일이라 쓰지 않습니다.
- **설정 위치**: Neovim 기본 경로 Windows `%LOCALAPPDATA%\nvim`, Linux `~/.config/nvim`.
  그 자리에 있던 설정·데이터는 `nvim.bak-<시각>`, `nvim-data.bak-<시각>`(Linux는 `~/.local/share`, `~/.local/state`, `~/.cache`의 `nvim`도)으로 옮겨 둡니다.
  되돌리려면 새 폴더를 지우고 `.bak-` 폴더 이름을 원래대로 바꾸면 됩니다.
- **`nvim` 실행 파일**: Windows는 `versions\current\bin`을 시스템 PATH 맨 앞에 넣습니다(관리자 확인 창 한 번).
  Windows는 시스템 PATH를 사용자 PATH보다 먼저 찾기 때문에, 시스템 PATH에 다른 Neovim이 있으면 이렇게 해야 새 버전이 실행됩니다.
  Linux는 `~/.local/bin/nvim` 링크를 만듭니다. 이 경로는 버전을 바꿔도 같으므로 한 번만 등록됩니다.
  `-NoPath`/`--no-path`로 끌 수 있고, 나중에 `nvim-version path` / `unpath`로 넣거나 뺄 수 있습니다.
- **나란히 설치**: `-AppName <이름>`/`--app <이름>`을 주면 기본 경로 대신 `<이름>` 폴더에 설치하고 기존 설정은 그대로 둡니다.
  이때는 `NVIM_APPNAME=<이름>`으로 실행하거나 `bin\nvk.cmd`/`bin/nvk`를 씁니다.
- `-NerdFont`/`--nerd-font`는 kickstart의 `vim.g.have_nerd_font = true`를 켭니다. Nerd Font가 아닌 글꼴에서는 켜지 마세요.
  꺼져 있으면 아이콘은 일반 유니코드 도형(▸ ✓ ● ◆)으로 표시합니다.

### 최신으로

```powershell
.\update.ps1              # Neovim 최신 안정판 + kickstart pull + 플러그인 + LSP/파서
.\update.ps1 -SkipNvim    # nightly나 직접 빌드한 Neovim을 계속 쓸 때
```

```bash
./update.sh
./update.sh --skip-nvim
```

`init.lua`나 `lua/kickstart/plugins/debug.lua`를 직접 고쳤으면 kickstart 업데이트는 멈추고 알려 줍니다.
내 설정은 `lua/custom/plugins/`에 새 파일로 두면 kickstart 업데이트와 충돌하지 않습니다.

### Neovim 버전

```powershell
.\nvim-version.ps1 install stable                 # 공식 릴리스 (stable | nightly | v0.12.6)
.\nvim-version.ps1 install -Build master -Use     # 소스에서 빌드 (git ref: 태그, 브랜치, 커밋)
.\nvim-version.ps1 install -From <URL|파일|폴더>  # 다른 곳에서 빌드한 것 (.zip/.tar.gz 또는 bin\nvim.exe 가 있는 폴더)
.\nvim-version.ps1 list -Remote                   # 설치된 버전(* 사용 중) + GitHub 릴리스
.\nvim-version.ps1 use v0.12.6
.\nvim-version.ps1 update                         # 최신 안정판 설치 후 전환
.\nvim-version.ps1 remove v0.12.5
```

Linux/macOS는 같은 명령을 `./nvim-version.sh install --build master --use`처럼 `--옵션` 형태로 씁니다.

- 설치 이름은 `nvim --version`의 버전입니다. 빌드는 `-build`, 가져온 것은 `-custom`이 붙습니다. `-Name`/`--name`으로 직접 정할 수 있습니다.
- 소스 빌드에 필요한 것: git, cmake, C 컴파일러(Windows는 Visual Studio Build Tools의 C++ 도구를 권장, Developer PowerShell에서 실행), Linux는 `gettext`, `ninja-build`도.
  ninja가 있으면 Ninja 생성기를 씁니다. `-Generator`/`--generator`로 바꿀 수 있습니다.
- 버전 폴더 위치는 환경 변수 `HEES_NVIM_VERSIONS`로 바꿀 수 있습니다.

### 플러그인만 (kickstart가 이미 깔려 있을 때)

```powershell
.\plugins.ps1 install | update | remove [-Purge] | status
```

`overlay/`의 파일을 kickstart 설정의 `plugin/hees.lua`, `lua/hees/`에 복사합니다. Neovim은 설정 폴더의
`plugin/*.lua`를 `init.lua` 다음에 자동으로 불러오므로, `init.lua`는 건드리지 않습니다. kickstart를 어떻게 설치했든
(`require 'custom.plugins'` 줄이 주석이든 없든) 동작합니다. 이 파일들은 kickstart clone의 `.git/info/exclude`에 들어가
kickstart의 `git status`에 나타나지 않습니다.

### 색상 테마와 LSP

- **색상**: [Catppuccin](https://github.com/catppuccin/nvim) Latte(밝은 테마). kickstart의 tokyonight 설정은 그대로 두고,
  이 플러그인이 그 다음에 `catppuccin-latte`로 바꿉니다. neo-tree, telescope, gitsigns, which-key, bufferline 색도 맞춥니다.
- **LSP**: kickstart `init.lua`의 `servers` 목록에서 켭니다. 서버는 처음 실행할 때 mason이 설치합니다.

  | 언어 | 서버 | |
  |---|---|---|
  | Lua | `lua_ls` | kickstart 기본 |
  | C/C++ | `clangd` | kickstart 예시 주석 해제 |
  | Rust | `rust_analyzer` | kickstart 예시 주석 해제 |
  | Python | `pyright` | kickstart 예시 주석 해제 |
  | Markdown | `marksman` | 추가 |
  | TOML / JSON / YAML / Bash | `taplo` / `jsonls` / `yamlls` / `bashls` | 추가 |

  목록은 `tools/patch-kickstart.lua`의 `LSP` 표에서 바꿉니다.

- **작업 루트로 홈 폴더를 쓰지 않음**: 언어 서버는 표시 파일(`.git`, `.luarc.json`, `pyproject.toml` 등)로 프로젝트 루트를 정합니다.
  홈 폴더에 이런 파일이 하나 있으면(예: lua_ls의 "Increase upper limit"를 누르면 생기는 `~/.luarc.json`) 그 서버가 **홈 폴더 전체**를
  프로젝트로 잡아 느려지고, lua_ls는 "Preloaded files has reached the upper limit (10000)" 안내를 띄웁니다.
  그래서 루트가 홈으로 나오면 홈 바로 아래까지만 다시 찾아 가장 가까운 프로젝트(`.git` 등)를 쓰고, 표시 파일이 없으면 그 파일의 폴더를,
  홈에 바로 있는 파일이면 서버를 띄우지 않습니다. 홈 밖의 프로젝트는 그대로입니다. 켜져 있는 모든 서버에 적용됩니다(`lua/hees/lsp_root.lua`).
  이 안내가 뜨면 "Increase upper limit"는 고르지 말고 `Esc`로 닫으세요.

### 코드 구조 보기 (outline, 호출·타입 계층)

- **Outline 사이드바** (`<Space>o`, 우클릭 **LSP ▸ Structure ▸ Outline sidebar** 또는 **File ▸ Code outline**):
  [aerial.nvim](https://github.com/stevearc/aerial.nvim)으로 지금 파일의 클래스·메서드·함수·필드·변수·상수를 오른쪽 창에 트리로 보여 줍니다.
  커서를 따라 지금 있는 위치가 강조되고, `Enter`나 더블클릭으로 그 코드로 이동합니다. LSP가 없으면 treesitter로 읽습니다.
  kickstart의 `gO`(telescope로 한 번 띄우는 심볼 목록)는 그대로입니다.
- **정의 미리보기** (`grp`, 우클릭 **LSP ▸ Peek definition**, VS Code의 Peek Definition): 커서 위 이름이 정의된 코드를
  떠 있는 창에 그대로 보여 줍니다. 함수·테이블·클래스 전체(끝은 treesitter로 찾고, 바로 위 문서 주석도 함께)가 원본처럼 색칠되어 나오고,
  스크롤과 접기(`za` `zc` `zo`, 왼쪽 접기 칸 클릭)가 됩니다. `Enter`나 더블클릭은 그 줄로 이동, `q`·`Esc`·다른 창으로 가면 닫힙니다.
  hover(`K`)는 서버가 정하는 요약이라 함수 본문이나 필드의 내용까지는 나오지 않습니다(lua_ls는 테이블에 `open: function`처럼
  이름만 보여 줍니다). 그 내용은 `grp`로 봅니다. 서버가 아직 작업 공간을 읽는 중(lua_ls는 처음 1분 남짓)이면 정의를 못 찾았다고 알립니다.
- **hover 창** (`K`): 동작은 그대로이고 창에 테두리를 두고 폭은 화면의 60%, 높이는 절반까지만 씁니다. 길면 `K`를 한 번 더 눌러 창 안으로 들어가 스크롤합니다
  (Neovim 기본 동작). 서버가 없는 버퍼의 `K`는 원래대로(`keywordprg`)입니다.
- **호출 계층** (우클릭 **LSP ▸ Structure ▸ Call hierarchy ▸**): Incoming(이 함수를 부르는 곳) / Outgoing(이 함수가 부르는 것). 결과는 quickfix 목록.
- **타입 계층** (**LSP ▸ Structure ▸ Type hierarchy ▸**): Supertypes / Subtypes.
- 호출·타입 계층은 Neovim 내장 LSP 기능이라 서버가 지원해야 합니다(지원하지 않으면 메뉴가 흐리게 표시). clangd, rust-analyzer, pyright는 호출 계층을 지원합니다.
- 실행 중의 호출 스택은 디버거 기능입니다: 디버깅 중 dap-ui의 Stacks 창, 또는 AI 디버그 분석(`<Space>ag`).

### 커밋·브랜치·태그와 비교

kickstart의 gitsigns는 보통 index(아직 stage하지 않은 변경)와 비교합니다. 비교 기준을 다른 커밋·브랜치·태그로 바꾸면
왼쪽 표시(`+` `~` `_`), `]c`/`[c` 이동, `<Space>hp`/`<Space>hi` 미리 보기, `<Space>hd` diff가 모두 그 기준과의 차이를 보여 줍니다.
입력하는 대로 바로 바뀌고, 버퍼는 실제 파일 그대로라 LSP·저장은 평소와 같습니다.

- **기준 고르기** (`<Space>hB`, 우클릭 **Git ▸ Compare with commit, branch or tag…**): index, HEAD, 브랜치(최근 순), 태그,
  최근 커밋 200개 중에서 고릅니다(telescope 목록, 입력하면 걸러짐). 맨 아래 **Other revision…**에서 `HEAD~3`, 해시, `main@{yesterday}`처럼 직접 써도 됩니다.
  지금 기준에는 `●`가 붙습니다. 없는 이름은 거절하고 기준은 그대로 둡니다.
- **바뀐 파일 목록** (`<Space>hF`, **Git ▸ Changed files**): 그 기준과 비교해 바뀐 파일을 트리로 보여 주는 gitsigns 창(`:Gitsigns diff <기준>`)을 엽니다.
  파일을 고르면 기준 쪽과 실제 파일을 나란히 비교하고, 실제 파일 쪽은 편집할 수 있습니다(`g?`로 키 보기). 기준이 index면 HEAD와 비교합니다.
  탐색기나 빈 버퍼에서 눌러도 지금 폴더가 속한 저장소의 기준을 씁니다.
- **지금 기준 표시**: 상태 줄의 git 부분에 `vs <기준>`이 붙고, 우클릭 메뉴 항목도 `Diff against <기준>`처럼 바뀝니다.
- **탐색기(neo-tree)도 같은 기준**: 작업 중인 변경과 함께, 그 기준 이후 커밋으로 바뀐 파일·폴더에도 git 표시가 붙습니다
  (neo-tree의 `:Neotree git_base=<기준>`과 같음). 열려 있는 탐색기는 바로, 나중에 여는 탐색기도 그 기준으로 보여 줍니다.
- **index로 되돌리기**: 목록의 맨 위 **Index** 또는 **Git ▸ Compare with index again**.
- 기준은 저장소마다 따로입니다: 고른 저장소의 버퍼에만 적용되고(나중에 여는 파일 포함), 다른 저장소는 각자 고른 기준(없으면 index)과 비교합니다.
  Neovim을 다시 켜면 index로 돌아갑니다. 기준을 고르지 않은 저장소에서 gitsigns 명령(`:Gitsigns change_base …`)으로 바꾼 것은 그대로 둡니다.
- **버퍼 안에서 바뀐 곳 보기** (`<Space>hv`, **Git ▸ Show changes in buffer**): 지워진 줄을 그 자리에 빨간 바탕으로 끼워 보여 주고,
  바뀐 줄에 색을 칠하고, 줄 안에서 바뀐 단어를 표시합니다(VS Code의 인라인 diff처럼). 셋 중 하나라도 꺼져 있으면 모두 켜고,
  모두 켜져 있으면 모두 끕니다. 모든 버퍼에 적용되고 비교 기준(index 또는 위에서 고른 것)을 따릅니다. 한 곳만 잠깐 볼 때는 `<Space>hi`.
- 기준이 있을 때 `<Space>hd`의 diff는 그 기준과 비교하고, 기준 쪽은 읽기 전용입니다(index 쪽처럼 고쳐서 `:w`하면 index에 들어가는 일이 없도록).
- gitsigns가 그 파일에 기준을 끝내 적용하지 못하면(예: 그 사이 지운 브랜치) 한 번 알려 줍니다.
- 기준이 index가 아닐 때 **stage는 막습니다**(`<Space>hs`, `<Space>hS`, `:Gitsigns stage_hunk` 등, 메뉴는 흐리게): 그때의 변경은 그 기준과의 차이라서 index에 그대로 넣으면
  엉뚱한 줄이 들어갈 수 있습니다. **reset**(`<Space>hr`)은 됩니다: 그 부분을 기준의 내용으로 되돌립니다.

### 출력 기록

스크립트가 화면에 낸 모든 출력은 `logs/<시각>-<스크립트>.log`에도 남습니다(`install`이 부른 다른 스크립트 출력도 같은 파일에).
설치·업데이트가 끝나면 Neovim을 직접 띄워 확인한 결과를 요약합니다: 색상 테마, 내 플러그인 로드 여부, 플러그인 목록,
켜진 LSP별 담당 파일 형식과 설치 여부, mason 도구 목록.

## 마우스

| 위치 | 왼쪽 클릭 | 가운데 클릭 | 오른쪽 클릭 |
|---|---|---|---|
| 편집기 | 커서 이동 | — | 컨텍스트 메뉴 |
| 선택 영역 | — | — | 선택 영역 메뉴 (잘라내기/복사, 코드 액션, 선택 영역 NES, git stage) |
| 버퍼 탭 | 전환, ×로 닫기 | 닫기 | 탭 메뉴 (다른 탭 닫기, 고정, 분할로 열기…) |
| 줄 번호 | 중단점 토글 (Ctrl+클릭: 조건부) | 줄 복사 | 붙여넣기 (두 번: 줄 잘라내기) |
| git 표시 | hunk 미리보기 | hunk 되돌리기 | hunk stage |
| 진단 표시 | 메시지 보기 | 코드 액션 | — |
| 접기 열 | 접기/펴기 | — | — |
| 탐색기 | 열기 (더블클릭) | — | 파일 메뉴 (Open in ▸ 창 골라서/세로 분할/가로 분할/새 탭, 새 파일/폴더, 이름 변경, 삭제, 복사/잘라내기/붙여넣기, 경로, 시스템 탐색기) |
| 디버그 UI | 제어 버튼 (dap-ui) | — | — |

마우스 옆 버튼(뒤로/앞으로)은 이동 기록을 따라 갑니다: 정의로 간 뒤(`grd`) **뒤로** 버튼이 `<C-o>`, **앞으로**가 `<C-i>`.

거터(줄 번호·git·진단·접기 열) 클릭은 [statuscol.nvim](https://github.com/luukvbaal/statuscol.nvim)의 기본 동작입니다.

### 탐색기에서 원하는 창에 열기

탐색기 안에서는 커서를 숨기고 줄 강조만으로 위치를 보여 줍니다(`:` 명령줄과 입력창에서는 커서가 보입니다).
줄 강조 색은 색상 테마의 선택(Visual) 색을 쓰고, 배경과 차이가 작으면(밝기 대비 1.5 미만) 글자 색을 섞어 더 진하게 합니다.
포커스가 탐색기를 떠나면(마우스로 다른 창 클릭, `<C-w>` 등 키보드 모두) 줄 강조가 **연해지고**(배경에서 40% 지점 색, 대비 1.15 이상 유지),
마우스나 키보드로 다시 들어오면 진해집니다. 그래서 진한 줄은 늘 지금 키 입력을 받는 목록에만 있습니다.
글자가 읽히는 범위(대비 4.5) 안에서만 바꾸고, 색상 테마를 바꾸면 다시 계산합니다. 어떤 테마에서도 위치가 잘 보이도록 하기 위함입니다.

| 키 | 우클릭 메뉴 | 동작 |
|---|---|---|
| `l`, `→` | — | 디렉토리: 펼치기 (이미 펼쳐져 있으면 첫 항목으로) / 파일: 열기 |
| `h`, `←` | — | 펼쳐진 디렉토리: 접기 / 파일이나 닫힌 디렉토리: 상위 디렉토리를 접고 그리로 이동 |
| `Enter`, 더블클릭 | Open | 마지막으로 있던 편집 창에 열기 (원하는 창을 먼저 클릭해 두면 그 창) |
| `w` | Open in ▸ Pick window… | 창마다 큰 글자가 뜸 → 글자를 누르거나 **그 창을 클릭** (`Esc` 취소). 편집 창이 하나면 바로 엶 |
| `s` / `S` | Open in ▸ Vertical / Horizontal split | 세로 / 가로로 나눠서 열기 |
| `t` | Open in ▸ New tab | 새 탭에 열기 |

`w`는 kickstart의 neo-tree에 원래 있는 키이고, 이 설정은 그 키에 필요한
[nvim-window-picker](https://github.com/s1n7ax/nvim-window-picker)만 설치합니다.
`h`/`l`은 탐색기 창 안에서만 바뀝니다(neo-tree 기본값의 `l` 미리보기 창 이동은 대신 쓰지 않습니다).
탐색기 안에서도 `<Space>`는 다른 창과 같은 리더 키입니다: which-key 목록이 뜨고, `<Space>`만 누르거나 천천히 눌러도
폴더가 접히거나 펼쳐지지 않습니다(neo-tree 기본값의 `<Space>` 폴더 접기/펼치기는 `Enter`, `l`/`h`로).

메뉴는 키보드로도 똑같이 씁니다. `<Space>m` 또는 `Shift+F10`으로 열고, `j`/`k`/방향키로 움직이고, `Enter`/`l`로
실행하거나 하위 메뉴를 열고, `h`로 한 단계 뒤로, `Esc`로 닫습니다. 마우스를 올리면 하위 메뉴가 열립니다.
쓸 수 없는 항목(LSP 미연결, 디버그 세션 없음 등)은 흐리게 표시되고 선택되지 않습니다. 항목 오른쪽에는 같은 일을 하는 키가 나옵니다.

```
편집기 메뉴                     LSP ▸            Debug ▸
  Paste            P             Rename symbol    Start debugging  F5
  Edit           ▸               Code action      Run to cursor
  ─────────                      Format buffer    Terminate
  Go to definition grd           Hover            Step           ▸
  Find references  grr           ─────            ─────
  Back from definition C-t       Go to        ▸   Toggle breakpoint Space b
  Go back        C-o             Structure    ▸   Breakpoints    ▸
  Go forward     C-i             Diagnostics  ▸   ─────
  ─────────                      ─────            Toggle debug UI  F7
  LSP            ▸               Inlay hints      Toggle REPL
  Debug          ▸               Restart LSP
  AI             ▸               LSP health
  Git            ▸   (Compare with commit, branch or tag…, Changed files, …)
  Search         ▸
  ─────────
  Window         ▸
  Buffer         ▸
  Tab            ▸
  File           ▸
```

돌아가기는 두 가지입니다. 돌아갈 곳이 없으면 흐리게 표시됩니다.

| 항목 | 키 | 돌아가는 곳 |
|---|---|---|
| Back from definition | `<C-t>` | **태그 스택**: 정의로 가기(`grd`)를 **시작한 곳**으로 바로. 그 뒤에 검색·`G` 등으로 돌아다녔어도 한 번에, 정의를 여러 번 타고 들어갔으면 한 단계씩 |
| Go back / Go forward | `<C-o>` / `<C-i>` | **이동 기록(jump list)**: 정의로 가기뿐 아니라 검색, `G`, `%`, 참조로 가기 같은 큰 이동을 하나씩 되짚음 |

`grd`는 둘 다에 기록하므로 정의를 보고 바로 돌아올 때는 어느 쪽이든 같고, 정의 파일 안에서 더 움직였다면 `<C-t>`가 출발점으로 바로 갑니다.

**Window ▸** 로 편집 창을 마우스로 나누고 정리합니다. 항목마다 Neovim 기본 창 명령을 그대로 실행합니다.

| 항목 | 같은 키 | |
|---|---|---|
| Split right / Split below | `<C-w>v` / `<C-w>s` | 세로 / 가로로 나누기 |
| Open in new tab | `:tab split` | 이 버퍼를 새 탭에서도 열기 |
| Move to new tab | `<C-w>T` | 이 창을 새 탭으로 옮기기 |
| Equalize sizes | `<C-w>=` | 창 크기 똑같이 |
| Close window / Close other windows | `<C-w>c` / `<C-w>o` | 이 창 / 나머지 창 닫기 |
| Quit Neovim | `:qa` | Neovim 종료 (아래) |

창이 하나뿐이면 옮기기·크기 맞추기·닫기 항목은 흐리게 표시됩니다(마지막 창은 `<C-w>c`로 닫히지 않습니다). 파일을 분할로 여는 것은 탐색기 우클릭
(**Open in ▸**)과 버퍼 탭 우클릭 메뉴에 있습니다.

**Quit Neovim**: 저장 안 한 파일이 없으면 바로 종료합니다. 있으면 메뉴로 묻습니다(파일 이름 표시) —
**Save all and quit** (`:wqa`) / **Quit without saving** (`:qa!`) / **Cancel**. 키보드 프롬프트가 아니라 메뉴라서 마우스만으로 끝낼 수 있습니다.
이름 없는 새 파일이 있으면 `:wqa`가 실패하고(E141) 메시지만 보이며 종료하지 않습니다.

**Buffer ▸** (지금 버퍼)

| 항목 | 같은 키 | |
|---|---|---|
| Next / Previous buffer | `]b` / `[b` | 다음 / 이전 버퍼 (Neovim 기본 키) |
| Find buffer… | `<Space><Space>` | 열린 버퍼 목록에서 고르기 (kickstart의 telescope) |
| Save / Save all | `:w` / `:wa` | 저장 / 전부 저장 (바뀐 것이 없으면 흐리게) |
| Close buffer | | 버퍼만 닫고 창은 그대로 (버퍼 탭 우클릭의 Close와 같음) |
| Close other buffers | | 나머지 버퍼 닫기 |

**Tab ▸** (탭 페이지: 창 배치를 하나씩 따로 가짐)

| 항목 | 같은 키 | |
|---|---|---|
| New tab | `:tabnew` | 새 탭 |
| Next / Previous tab | `gt` / `gT` | 다음 / 이전 탭 |
| Close tab / Close other tabs | `:tabclose` / `:tabonly` | 이 탭 / 나머지 탭 닫기 |

탭이 하나뿐이면 이동·닫기 항목은 흐리게 표시됩니다.

## AI (Claude / Codex / Gemini)

설치된 AI CLI(GPT는 `codex`)를 다음 편집 제안, 코드 분석, 디버그 상태 분석에 씁니다. 작업마다 다른 백엔드·모델을 쓸 수 있습니다. 모든 요청은 무엇을 실행했고 무엇을 주고받았는지 그대로 기록되고, 요청 기록 창에서 볼 수 있습니다.
우클릭 메뉴의 **AI ▸**에 모두 있습니다.

### 다음 편집 제안 (NES)

최근 편집(diff)과 커서 주변 코드를 보내 다음 편집을 제안받습니다. 제안은 화면에 diff로 표시되고(지울 줄은 빨강, 넣을 줄은 초록), 고르기 전까지 파일은 바뀌지 않습니다.

| 키 | 메뉴 (AI ▸) | 하는 일 |
|---|---|---|
| `<Space>an` | Suggest next edit | 제안 요청 (비주얼 모드: 선택 영역 기준) |
| `<Space>aa` | Jump to / apply suggestion | 제안 위치로 이동, 이미 그 위치면 적용 |
| `<Space>ad` | Dismiss suggestions | 제안 지우기 |
| `<Space>at` | Auto next-edit suggest | 편집 후 잠시 멈추면 자동 요청 (기본 꺼짐) |

- 요청 중에는 커서 줄 끝에 백엔드·모델·경과 시간이 돌아가며 표시됩니다.
- 적용 직전에 대상 줄이 그사이 바뀌었으면 적용하지 않고 알려 줍니다. 버퍼를 고치면 제안은 사라집니다.

### 코드 분석 (LSP 정보와 함께)

| 키 | 메뉴 (AI ▸) | 하는 일 |
|---|---|---|
| `<Space>ax` | Explain … | 코드가 무엇을 하고 어떻게 동작하는지 설명 |
| `<Space>ar` | Review … for bugs | 버그, 놓친 경우, 오류 처리, 위험한 패턴을 줄 번호와 고칠 방법으로 |
| `<Space>aq` | Ask about …… | 질문을 입력해 물어보기 |
| `<Space>ac` | Cancel running request | 진행 중인 요청(NES 포함) 취소 |

- **대상**: 비주얼 모드면 선택 영역, 아니면 LSP 문서 심볼로 찾은 **커서가 있는 함수(없으면 클래스)**, 그것도 없으면 커서 주변 ±30줄.
- **함께 보내는 LSP 정보**: 붙어 있는 서버, 그 범위의 진단(오류·경고), 커서 위치의 hover(타입·문서), 커서 아래 심볼의 정의 위치와 그 소스,
  참조 위치, 파일의 심볼 개요. 각 요청은 1.5초 안에 답이 없으면 빼고 보냅니다.
- **답**: 오른쪽 Markdown 창에 표시됩니다(`q`로 닫기). 기본으로 한국어로 답하게 합니다. 요청마다 새 대화(새 버퍼)가 되고, 이전 대화는 지워지지 않습니다.
- `:Ai explain` / `:Ai review` / `:Ai ask 질문` (범위를 주면 `:10,30Ai review`처럼 그 줄들).

### 디버그 상태 분석 (`<Space>ag`)

디버거(nvim-dap)가 중단점이나 예외에서 멈췄을 때, 디버거만 아는 정보를 모아 AI에 묻습니다.

- **보내는 것**: 멈춘 이유(중단점, 예외, step 등)와 예외 정보, 현재 위치와 주변 소스(현재 줄 표시), 호출 스택(최대 25단계),
  현재 프레임의 변수(scope별, 구조체·리스트 같은 값은 한 단계 펼침), 그 파일의 LSP 진단.
- **묻는 것**: 왜 여기서 멈췄는지, 이상해 보이는 값, 버그의 원인 후보, 다음에 확인할 것. 원하면 질문을 직접 입력할 수 있습니다.
- 키 `<Space>ag`, 우클릭 **AI ▸ Debug state ▸** 또는 **Debug ▸ Ask AI ▸**, `:Ai debug [질문]`. 멈춘 상태가 아니면 메뉴가 흐리게 표시됩니다.
- 답은 코드 분석과 같은 오른쪽 창에 나옵니다.

### 이어서 질문하기 (후속 질문)

분석·디버그 답은 **대화**가 되어, 같은 맥락에서 계속 물을 수 있습니다.

| 어디서 | 키 | 어느 대화로 |
|---|---|---|
| 답 창 | `a` | 그 창의 대화 |
| 코드 창 | `<Space>af` (AI ▸ Follow-up question…) | **가장 최근** 대화. 입력칸에 `후속 질문 → [Review cart.py:10-42 · codex]`처럼 어느 대화인지 나옵니다 |
| 어디서나 | `<Space>aF` (AI ▸ Conversations) | 이어 갈 수 있는 대화 목록에서 골라 `c` |
| 요청 기록 | `c` | 고른 요청이 속한 대화 |

- 답 창에는 질문마다 `## Q1: Review`, `## Q2: 질문…`이 쌓입니다. 맨 위에 작업·백엔드·모델·질문 수가 보입니다.
- 후속 질문은 그 대화를 시작한 **작업·백엔드·모델 그대로** 갑니다(Review로 시작했으면 Review 설정).
- **보내는 것**: 첫 요청(코드·LSP·디버거 정보) 그대로 + 지금까지의 질문과 답 + 새 질문. CLI의 세션 기능을 쓰지 않아 claude·codex·gemini가 똑같이 동작하고,
  실제로 보낸 내용이 요청 기록에 그대로 남습니다. 60,000자를 넘으면 오래된 답부터 빼고 보내며(`dropped_turns`로 기록), 첫 요청과 질문들은 늘 보냅니다.
- 지난 세션의 대화도 요청 기록(30일)에서 다시 만들어 이어 갈 수 있습니다.
- 다음 편집 제안(NES)은 대화가 아닙니다.
- `:Ai follow [질문]`, `:Ai conversations`.

### 작업별 백엔드와 모델

작업마다 백엔드와 모델을 따로 정할 수 있습니다. 비워 둔 것은 기본값을 따릅니다.

| 작업 | 쓰이는 곳 |
|---|---|
| Next edit (`nes`) | 다음 편집 제안 |
| Explain / Review / Ask | 코드 분석 |
| Debug state (`debug`) | 디버그 상태 분석 |

- **백엔드**: 작업 설정 → 전체 기본 백엔드.
- **모델**: 작업 설정(백엔드마다 따로 저장) → 기본값(claude 다음 편집은 `haiku`, 나머지는 CLI 기본 모델).

| 키 | 하는 일 |
|---|---|
| `<Space>ab` | 작업 고르기(전체 기본 / Next edit / Explain / Review / Ask / Debug state) → 백엔드 고르기(기본 따르기 / claude / codex / gemini) |
| `<Space>am` | 작업 고르기 → 모델 고르기(claude는 `haiku`·`sonnet`·`opus`, `직접 입력…`, `(기본값)`) |
| `<Space>as` | 커서 위치에 설정 메뉴: 작업마다 지금 값 → Backend / Model / Reset (`j`/`k`, `Enter`, `h`, `Esc`) |

- 목록에는 지금 값이 함께 보이고(`Explain: codex / CLI 기본`), 고른 값에는 `●`가 붙습니다.
- 우클릭 **AI ▸ Backends & models ▸** 도 같은 메뉴입니다.
- codex·gemini 모델은 그 CLI가 받는 이름을 `직접 입력…`으로 넣습니다.
- **명령**: `:Ai task review backend codex`, `:Ai task review model <이름>`(`default`면 기본값), `:Ai task review reset`, `:Ai status`(전체 보기).
- 설정은 `<설정 폴더>/data/ai/state.json`. 예전 "다음 편집 모델 / 분석 모델" 설정은 처음 불러올 때 작업별 설정으로 옮겨집니다.

### 요청 기록 (`<Space>al`, AI ▸ Request log)

새 탭에 왼쪽은 요청 목록(최근 것부터, 7일), 오른쪽은 고른 요청의 전체 기록이 나옵니다.
`g`를 누르면 **대화 목록**(분석·디버그 대화만, 대화 하나에 한 줄, 오른쪽은 질문과 답)으로 바뀌고, 다시 `g`면 요청 목록으로 돌아옵니다.
`<Space>aF`는 이 창을 대화 목록으로 엽니다.

- **목록**: 상태(`…` 실행 중, `✓` 성공, `✗` 실패), 시각, 작업(nes/explain/review/ask/debug), 백엔드/모델, 걸린 시간, 제목. 실행 중인 요청도 바로 나타나고 끝나면 갱신됩니다.
- **기록**: 실행한 **명령**, 작업 폴더, stdin으로 보낸 **입력(프롬프트) 전체**, 받은 **출력(답) 전체**, stderr, 종료 코드, 결과(예: `2 edits shown`, `parse error …`).
- 키: `j`/`k`나 클릭으로 이동하면 오른쪽이 바뀜, `<CR>`/`l` 기록으로, `h` 목록으로, `g` 요청/대화 목록 전환, `c` 그 대화에 후속 질문, `y` 명령 복사, `Y` 답 복사, `o` 원본 파일 열기, `r` 새로고침, `q` 닫기.
- 원본: `<설정 폴더>/data/ai/logs/<날짜>.jsonl` — 요청 하나가 한 줄(JSON)이고, 위 내용을 가공하지 않고 그대로 남깁니다. 위치는 `HEES_NVIM_DATA`로 바꿀 수 있습니다.

### 실행 방식

- CLI는 도구를 끄고 읽기 전용으로 실행해 파일을 건드리지 않습니다. 프롬프트는 stdin으로 보냅니다.
  - claude: `claude -p --output-format text --tools "" --no-session-persistence --model <모델>`
  - codex: `codex exec --skip-git-repo-check --ephemeral -s read-only --color never -o <파일> -`
  - gemini: `gemini -p <짧은 지시> -o text --approval-mode plan`
- CLI가 로그인되어 있지 않으면 바로 멈추고 알려 줍니다. 터미널에서 `claude` / `codex` / `gemini`를 한 번 실행해 로그인하세요.
- Windows의 npm 래퍼(`claude.cmd`, `gemini.cmd`)는 `cmd /c` 인용 문제를 피하려고 래퍼가 가리키는 프로그램을 직접 실행합니다.
- `:Nes …` 명령(request, accept, dismiss, …)도 그대로 씁니다.

## 추가되는 키

kickstart 키와 Neovim 기본 키는 바꾸지 않습니다. 이 설정이 새로 쓰는 키는 아래가 전부입니다.

| 키 | 모드 | 동작 |
|---|---|---|
| 오른쪽 클릭 | 노멀/비주얼/입력 | 컨텍스트 메뉴 (기본 PopUp 메뉴 대신) |
| `<Space>m`, `Shift+F10` | 노멀/비주얼 | 컨텍스트 메뉴 |
| 마우스 옆 버튼 (뒤로/앞으로) | 노멀 | 이동 기록 뒤로 `<C-o>` / 앞으로 `<C-i>` |
| `<Space>o` | 노멀 | 코드 구조(outline) 사이드바 열기·닫기 |
| `grp` | 노멀 | 정의 미리보기: 정의된 코드를 떠 있는 창에(스크롤·접기, `Enter` 이동) |
| `<Space>hB` | 노멀 | git 비교 기준 고르기: 커밋·브랜치·태그 (위 절) |
| `<Space>hF` | 노멀 | 그 기준과 비교해 바뀐 파일 목록 |
| `<Space>hv` | 노멀 | 버퍼 안에서 바뀐 곳 보기/숨기기: 지워진 줄, 바뀐 줄·단어 |
| `<Space>a…` | 노멀/비주얼 | AI: 다음 편집, 코드·디버그 분석, 후속 질문(`af`, `aF`), 작업별 백엔드/모델, 요청 기록 (위 표) |
| `a` | AI 답 창 안 | 그 대화에 후속 질문 |

`K`(hover)는 같은 동작에 창 모양(테두리, 크기 제한)만 바꿉니다.
kickstart의 키는 그대로입니다: 탐색기 `\`, 디버그 `F5` `F1` `F2` `F3` `F7` `<Space>b` `<Space>B`, LSP `grd` `grr` `gri` `grt` `grD` `grn` `gra` `gO` `gW`, 검색 `<Space>s…`, git `<Space>h…`.

## 테스트

```powershell
nvim --headless -c "luafile tests/smoke.lua"      # 메뉴, 탐색기, NES, AI 실행·기록·뷰어, LSP 정보 수집, 분석, git 비교 기준 (실제 AI 호출 없음)
nvim --headless -c "luafile tests/nes-live.lua"   # 실제 CLI로 다음 편집과 분석을 한 번씩 (HEES_LIVE_BACKENDS=claude,codex 로 고르기)
```

## 파일

```
kickstart.nvim/
├─ install.ps1  install.sh        전체 설치
├─ update.ps1   update.sh         전체 업데이트
├─ nvim-version.ps1 / .sh         Neovim 버전 관리
├─ kickstart.ps1 / .sh            kickstart.nvim 설치·업데이트
├─ plugins.ps1 / .sh              overlay 설치·업데이트·제거
├─ bin/nvk.cmd  bin/nvk           (선택) -AppName 으로 나란히 설치했을 때의 실행기
├─ overlay/                       kickstart 설정에 복사되는 플러그인
│  ├─ plugin/hees.lua             진입점 (init.lua 다음에 자동 로드)
│  └─ lua/hees/ (colors, ui, window_picker, explorer, outline, git_base, menu, context, util, nes/, ai/)
├─ logs/                          (git 제외) 스크립트 출력 기록
├─ tools/
│  ├─ patch-kickstart.lua         kickstart 자체 기능 켜기 (두 OS 공통, nvim -l 로 실행)
│  ├─ sync.lua                    헤드리스로 플러그인/mason/파서 설치·업데이트 대기
│  └─ common.ps1  common.sh
├─ tests/smoke.lua  tests/nes-live.lua
└─ versions/                      (git 제외) 설치된 Neovim
```
