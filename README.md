# Frutiger Aero Emacs

GNU Emacs 31 için Frutiger Aero (gökyüzü, su, cam ve çim yeşili) temalı, **standart Emacs tuş düzeniyle** çalışan sade bir geliştirme ortamı.

Renk paleti doğrudan Frutiger Aero duvar kâğıdı gradyanlarından (`#075fc9 → #1695e8 → #4ecaf6 → #e9fdff`, kenarlık ` #33ccff → #3ae8c4`, çim yeşili `#8be45c`) uyarlandı. Açık buz mavisi yüzeyler, parlak turkuaz vurgular, Fira Code/Fira Sans fontları, hafif pencere saydamlığı (`alpha-background`) ve cam küreli bir açılış ekranı içerir.

![Frutiger Aero Emacs](screenshots/emacs-cpp.png)

## Özellikler

- **Tema ve arayüz:** Özel `frutiger-aero` teması, cam efekti (Hyprland/compositor blur ile uyumlu), cam küreli ve tıklanabilir butonlu `*Frutiger Aero*` ana ekranı, Fira Code + Fira Sans, sekmeler (`tab-bar`), `which-key`.
- **Standart tuş düzeni:** Evil/Vim modu yok; klasik Emacs kısayolları korunur.
- **Tamamlama yığını:** Vertico, Orderless, Marginalia, Consult, Embark, Corfu, Cape, Yasnippet.
- **LSP:** Yerleşik **Eglot** ile C/C++ (`clangd`), Python (`basedpyright` + `ruff` biçimlendirme), CMake (`neocmakelsp`), GLSL (`glsl_analyzer`).
- **Tree-sitter:** `c`, `cpp`, `python`, `cmake` gramerleri kuruluysa otomatik olarak `*-ts-mode` modlarına geçer; kurulu değilse klasik modlara düşer.
- **Git & Proje:** Magit, `project.el` entegrasyonu (`CMakeLists.txt` / `pyproject.toml` ile `.git` olmadan da proje kökü bulur), proje genelinde `ripgrep` araması.

## Dosya Yapısı

| Dosya | Görevi |
|---|---|
| `early-init.el` | Açılış hızı ve erken pencere ayarları |
| `init.el` | Ana yapılandırma (tuşlar, paketler, Eglot, Tree-sitter, tamamlama) |
| `themes/frutiger-aero-theme.el` | Özel Frutiger Aero teması |
| `lisp/my-home.el` | Cam küreli, tıklanabilir `*Frutiger Aero*` ana ekranı |
| `lisp/my-tools.el` | CMake derle/çalıştır/test/GDB, `ruff` ve Eglot biçimlendirme komutları |

## Kurulum

### 1. Sistem araçları

Arch Linux için temel paketler ve fontlar (kod fontu Fira Code, arayüz fontu Fira Sans):

```bash
sudo pacman -S --needed git make cmake base-devel python-pip clang gdb \
  ttf-fira-code ttf-fira-sans ripgrep vulkan-headers vulkan-validation-layers
```

LSP sunucuları (istemci Eglot'u sistem paketi olmadan da kullanabilir):

- **C/C++:** `clangd` (`clang` paketiyle gelir).
- **CMake:** [`neocmakelsp`](https://github.com/neocmakelsp/neocmakelsp) (`neocmakelsp stdio` çalıştırır; PyPI'deki eski `cmake-language-server` Python 3.14'te çalışmaz).
- **Python:** `basedpyright` ve `ruff` (bir sanal ortama `pip install basedpyright ruff` ile kurup binary'leri `~/.local/bin` içine symlink'leyebilirsin).
- **GLSL:** [`glsl_analyzer`](https://github.com/nolanderc/glsl_analyzer) binary'sini `~/.local/bin/glsl_analyzer` olarak koy.

`init.el`, `~/.local/bin` dizinini otomatik olarak `PATH` ve `exec-path` başına ekler.

### 2. Yapılandırmayı klonla

Eğer `~/.emacs.d` dizini boşsa (veya mevcut yapılandırmanı yedeklediysen) doğrudan oraya klonla:

```bash
git clone https://github.com/KULLANICI_ADIN/emacs-frutiger-aero.git ~/.emacs.d
```

> `KULLANICI_ADIN` yerine kendi GitHub kullanıcı adını yaz. Repo URL'sini SSH ile aldıysan `git@github.com:KULLANICI_ADIN/emacs-frutiger-aero.git` adresini de kullanabilirsin.

Mevcut `~/.emacs.d`'ini silmek istemiyorsan dosyaları farklı bir yerde tutup symlink de kurabilirsin (`~/.emacs.d/init.el`, `early-init.el`, `lisp/` ve `themes/` birlikte aynı kökte durmalı).

### 3. İlk açılış

- Eksik ELPA paketleri ilk açılışta otomatik olarak kurulur (paket deposu olarak GNU ELPA, NonGNU ELPA ve resmî MELPA aynası `mirrorservice.org` tanımlıdır).
- **Tree-sitter gramerleri:** `git` ve bir C derleyicisi (`gcc`/`clang`) kurulu olduktan sonra Emacs içinde bir kez çalıştır:

  ```text
  M-x my/install-tree-sitter-grammars
  ```

  Ardından Emacs'ı yeniden başlat.

## Kısayollar

Ön ek menülerinde **which-key** penceresi seçenekleri otomatik listeler.

### Genel ve Arama

| Kısayol | İşlev |
|---|---|
| `C-x C-f` | Dosya aç |
| `C-x b` | Tampon değiştir (önizlemeli, Vertico) |
| `C-c s` | Proje içinde metin ara (`ripgrep`) |
| `C-c S` | `consult-ripgrep` ile ara (`C-u C-c S` ile dizin seçerek) |
| `M-s r` | `consult-ripgrep` kısayolu |
| `M-s l` | Dosyada satır satır önizlemeli ara (`consult-line`) |
| `M-y` | Kopyalananlar listesini göz at (`consult-yank-pop`) |
| `C-x g` | Magit durumu |
| `C-x M-g` | Magit komut menüsü |
| `C-.` | İmleçteki öğe üzerinde eylem menüsü (Embark) |
| `C-;` | Embark varsayılan eylem |
| `C-h B` | Embark ile tüm kısayolları listele |

### Proje / CMake (`C-c b` ve `C-c p`)

| Kısayol | İşlev |
|---|---|
| `C-c b` (veya `C-c p b`) | Projeyi derle (ilk seferde `build/` klasörünü otomatik yapılandırır) |
| `C-c p c` | CMake yapılandır (`Debug`, `Release` vb. seçerek) |
| `C-c p r` | Derlenen programı çalıştır |
| `C-c p t` | `ctest` ile testleri çalıştır |
| `C-c p d` | GDB ile hata ayıklamayı başlat |
| `C-c p m` | Proje kökünde istediğin derleme komutunu çalıştır (`compile`) |
| `C-c p s` | Projede metin ara |
| `C-c p k` | Projeye ait tüm tamponları kapat |

`compile` tamponunda hata satırlarının üstünde `RET` ilgili koda atlar. `M-g n` / `M-g p` sonraki / önceki hataya gider.

### LSP / Kod (`C-c l`)

| Kısayol | İşlev |
|---|---|
| `M-.` | Tanımına git (`xref`) |
| `M-?` | Referansları bul |
| `C-c l a` | Kod aksiyonları (hızlı düzeltmeler, include ekleme vb.) |
| `C-c l r` | Sembolü projede yeniden adlandır |
| `C-c f` (veya `C-c l f`) | Biçimlendir (Python: `ruff`, diğerleri: LSP format / indent) |
| `C-c l d` | Sembolün dokümantasyonunu ayrı pencerede göster |
| `C-c l i` | Implementasyona git |
| `C-c l t` | Tip tanımına git |
| `C-c l o` | Import / include düzenle (`organize imports`) |
| `C-c l e` | Dosyadaki tüm tanılamaları (hata/uyarı) listele |
| `C-c l n` / `C-c l p` | Sonraki / önceki tanılama (Flymake) |
| `C-c l R` | LSP sunucusunu yeniden bağla |

Kod yazarken **Corfu** tamamlama penceresi otomatik açılır (`TAB` ile gezin, `RET` ile seç).

### Ana Ekran

Açılışta `*Frutiger Aero*` gelir. `TAB` ile butonlar arasında gezinip `RET` ile seçebilir ya da tek harfli kısayolları kullanabilirsin:

- `f`: Dosya aç, `r`: Son dosyalar, `o`: Proje aç
- `v`: Özel proje kısayolu (`init.el` içinde `my/home-project-shortcut` ayarlanırsa görünür; örn. `(setq my/home-project-shortcut "~/projem")`)
- `b`: Derle, `c`: CMake ayarla
- `m`: Magit, `e`: `init.el` düzenle, `g`: Ekranı yenile, `q`: Ana ekranı kapat
- `1`–`5`: Listelenen son dosyaları doğrudan aç

## Cam Efekti ve Wayland Notu

- Opaklığı değiştirmek için: `M-x my/set-glass-opacity RET 96` (`50`–`100` arası; `100` tamamen opak).
- Kalıcı değiştirmek için `init.el` içindeki `(defvar my/glass-opacity 96 ...)` değerini düzenle.
- Eğer X11 (`pgtk` olmayan) Emacs derlemesi kullanıyorsan Hyprland altında XWayland'a ihtiyacın olur. Yerel Wayland için `emacs-pgtk` paketini öneririz; bu yapılandırma her iki derlemeyle de çalışır.

## Lisans

[MIT](LICENSE)
