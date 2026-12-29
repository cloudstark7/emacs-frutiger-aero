;;; init.el --- Frutiger Aero Emacs yapılandırması -*- lexical-binding: t; -*-

;; Bu yapılandırma:
;;   - Standart Emacs tuş düzeni
;;   - Frutiger Aero cam teması (tema: themes/frutiger-aero-theme.el)
;;   - C/C++ (clangd), CMake (neocmakelsp + CMake komutları),
;;     GLSL (glsl_analyzer) ve Python (basedpyright + ruff) desteği
;;   - Eglot (yerleşik LSP istemcisi), Vertico + Orderless + Consult + Corfu
;;
;; Kullanım kılavuzu ve kısayol listesi için: ~/.emacs.d/README.md

;; ============================================================================
;; 1. Paket deposu ve kullanıcı dizinleri
;; ============================================================================

(require 'package)
;; Not: melpa.org/packages/ artık klasik archive-contents döndürmüyor; resmî MELPA
;; aynası (mirrorservice.org) standart archive-contents dosyasını eksiksiz sunuyor.
(setq package-archives
      '(("gnu"    . "https://elpa.gnu.org/packages/")
        ("nongnu" . "https://elpa.nongnu.org/nongnu/")
        ("melpa"  . "https://www.mirrorservice.org/sites/melpa.org/packages/")))
(setq package-archive-priorities '(("gnu" . 20) ("nongnu" . 15) ("melpa" . 5)))
;; Magit'in kendi global tuşlarını tek başına atamasını engelle (aşağıda biz atıyoruz).
(setq magit-define-global-key-bindings nil)
(package-initialize)

;; Batch (-Q) kurulumunda `custom-save' çalışmadığı için seçili paket listesi
;; kalıcı yazılmadı; `M-x package-autoremove' kurulu paketleri silmesin diye
;; burada açıkça tanımlıyoruz (bağımlılıklar dahil tüm kurulu paketler).
(setq package-selected-packages
      '(cape cmake-mode cond-let consult corfu embark embark-consult glsl-mode
        llama magit magit-section marginalia orderless rainbow-delimiters
        vertico with-editor yasnippet))

;; Yeni bir makinede (temiz `elpa/' ile) ilk açılışta eksik paketleri kur.
(require 'cl-lib)
(let ((my-packages '(cape cmake-mode consult corfu embark embark-consult
                     glsl-mode magit marginalia orderless
                     rainbow-delimiters vertico yasnippet)))
  (when (cl-some (lambda (p) (not (package-installed-p p))) my-packages)
    (package-refresh-contents)
    (dolist (pkg my-packages)
      (unless (package-installed-p pkg)
        (package-install pkg)))
    ;; Yeni kurulan paketlerin load-path ve autoload'larını bu oturumda da tanıt.
    (package-initialize)))

;; LSP ve yardımcı araçlar ~/.local/bin altında kurulu (sudo gerektirmez).
(let ((local-bin (expand-file-name "~/.local/bin")))
  (when (file-directory-p local-bin)
    (add-to-list 'exec-path local-bin)
    (setenv "PATH" (concat local-bin path-separator (getenv "PATH")))))

;; Kişisel ayarlar için dizinler
(dolist (dir '("lisp" "backups" "auto-saves"))
  (make-directory (locate-user-emacs-file dir) t))
(add-to-list 'load-path (locate-user-emacs-file "lisp"))
(add-to-list 'custom-theme-load-path (locate-user-emacs-file "themes"))

(require 'my-tools)
(require 'my-home)
;; Ana ekrana isteğe bağlı özel proje kısayolu (v tuşu) eklemek için:
;; (setq my/home-project-shortcut "~/projelerim/benim-projem")

;; Emacs Customize dosyasını ayır (init.el temiz kalsın).
(setq custom-file (locate-user-emacs-file "custom.el"))
(load custom-file 'noerror 'nomessage)

;; ============================================================================
;; 2. Temel davranış ve dosya düzeni
;; ============================================================================

(setq use-short-answers t
      confirm-kill-emacs #'y-or-n-p
      ring-bell-function #'ignore
      help-window-select t
      kill-do-not-save-duplicates t
      select-enable-clipboard t
      tab-always-indent 'complete
      require-final-newline t
      sentence-end-double-space nil
      read-process-output-max (* 4 1024 1024)) ; LSP veri aktarımını hızlandırır

;; Yedek ve otomatik kayıt dosyaları proje klasörlerini kirletmesin.
(setq backup-directory-alist `(("." . ,(locate-user-emacs-file "backups")))
      auto-save-file-name-transforms `((".*" ,(locate-user-emacs-file "auto-saves/") t))
      backup-by-copying t
      version-control t
      delete-old-versions t
      kept-new-versions 5
      kept-old-versions 2
      create-lockfiles nil)

;; Kullanışlı yerleşik modlar
(savehist-mode 1)
(save-place-mode 1)
(recentf-mode 1)
(global-auto-revert-mode 1)
(delete-selection-mode 1)
(electric-pair-mode 1)
(show-paren-mode 1)
(column-number-mode 1)
(when (fboundp 'context-menu-mode) (context-menu-mode 1))
(setq recentf-max-saved-items 50
      recentf-exclude `(,(rx ".emacs.d/elpa/" (* anychar) eos)
                        ,(rx ".emacs.d/eln-cache/" (* anychar) eos)
                        "/tmp/" "\\.gz$"))

;; Proje kökü: CMakeLists.txt olan klasörleri (.git olsa da olmasa da) proje say.
(require 'project)
(dolist (marker '("CMakeLists.txt" "pyproject.toml" "compile_commands.json"))
  (add-to-list 'project-vc-extra-root-markers marker))
(when (boundp 'project-mode-line) (setq project-mode-line t))

;; Derleme çıktıları (M-x compile, C-c b vb.)
(require 'compile)
(setq compilation-skip-threshold 2
      compilation-always-kill t
      compilation-scroll-output 'first-error)
(add-hook 'compilation-filter-hook #'ansi-color-compilation-filter)

;; ============================================================================
;; 3. Frutiger Aero görünüm, fontlar ve cam efekti
;; ============================================================================

;; Hyprland blur + duvar kâğıdı bu hafif saydamlıktan içeri görünür.
(defvar my/glass-opacity 96
  "Cam efekti opaklığı (50-100 arası; 100 tamamen opak).")

(load-theme 'frutiger-aero t)

(when (display-graphic-p)
  (menu-bar-mode -1)
  (tool-bar-mode -1)
  (scroll-bar-mode -1)
  (when (fboundp 'pixel-scroll-precision-mode)
    (pixel-scroll-precision-mode 1)))

;; Sekme çubuğu (birden fazla sekme açıkken görünür).
(when (fboundp 'tab-bar-mode)
  (setq tab-bar-show 1
        tab-bar-new-button-show nil
        tab-bar-close-button-show nil)
  (tab-bar-mode 1))

(defun my/apply-frame-style (frame)
  "FRAME üzerinde Fira fontlarını ve cam efektini uygula."
  (when (display-graphic-p frame)
    (when (find-font (font-spec :family "Fira Code"))
      (set-face-attribute 'default frame :family "Fira Code" :height 130 :weight 'regular)
      (set-face-attribute 'fixed-pitch frame :family "Fira Code" :height 1.0)
      (set-face-attribute 'fixed-pitch-serif frame :family "Fira Code" :height 1.0))
    (when (find-font (font-spec :family "Fira Sans"))
      (set-face-attribute 'variable-pitch frame :family "Fira Sans" :height 1.15)
      (dolist (face '(mode-line mode-line-inactive header-line tab-bar
                      frutiger-home-button frutiger-home-button-green
                      frutiger-home-button-hover))
        (when (facep face)
          (set-face-attribute face frame :family "Fira Sans"))))
    (set-frame-parameter frame 'alpha-background my/glass-opacity)
    (set-frame-parameter frame 'internal-border-width 4)))

(my/apply-frame-style (selected-frame))
(add-to-list 'default-frame-alist `(alpha-background . ,my/glass-opacity))
(add-hook 'after-make-frame-functions #'my/apply-frame-style)

;;;###autoload
(defun my/set-glass-opacity (value)
  "Tüm grafik pencerelerin cam opaklığını VALUE (50-100) yap."
  (interactive (list (read-number "Cam opaklığı (50-100, 100=opak): " my/glass-opacity)))
  (when (< value 50)
    (user-error "Metin okunaklılığı için değer en az 50 olmalı"))
  (when (> value 100)
    (user-error "Değer en fazla 100 olabilir"))
  (setq my/glass-opacity value)
  (setf (alist-get 'alpha-background default-frame-alist) value)
  (dolist (f (frame-list))
    (when (display-graphic-p f)
      (set-frame-parameter f 'alpha-background value))))

(setq frame-title-format '("%b" (buffer-modified-p " •") "  —  Emacs")
      icon-title-format frame-title-format)

;; which-key: bir ön tuşa (örn. C-c p) bastığında olası devamları gösterir (yerleşik).
(require 'which-key)
(setq which-key-idle-delay 0.6
      which-key-side-window-max-height 0.28)
(which-key-mode 1)

;; ============================================================================
;; 4. Minibuffer ve tampon içi tamamlama (Vertico, Orderless, Corfu, Consult)
;; ============================================================================

(require 'vertico)
(setq vertico-cycle t
      vertico-resize t)
(vertico-mode 1)

(require 'orderless)
(setq completion-styles '(orderless basic)
      completion-category-overrides '((file (styles partial-completion)))
      completion-pcm-leading-wildcard t)

(require 'marginalia)
(marginalia-mode 1)

(require 'corfu)
(setq corfu-auto t
      corfu-auto-delay 0.2
      corfu-auto-prefix 2
      corfu-cycle t
      corfu-preselect 'prompt
      corfu-quit-at-boundary t
      corfu-quit-no-match 'separator)
(global-corfu-mode 1)

;; Corfu açıkken RET adayı seçip tamamlasın; C-j satır sonuna geçsin.
(with-eval-after-load 'corfu
  (define-key corfu-map (kbd "RET") #'corfu-insert)
  (define-key corfu-map (kbd "C-j") #'corfu-insert))

(require 'cape)
;; LSP capf'i öncelikli kalsın diye Cape kaynaklarını düşük öncelikli (sondan) ekle.
(add-hook 'completion-at-point-functions #'cape-keyword 90)
(add-hook 'completion-at-point-functions #'cape-dabbrev 90)
(add-hook 'completion-at-point-functions #'cape-file 95)

;; LSP snippet yer tutucuları için yasnippet (ek paket koleksiyonu olmadan temiz çalışır).
(require 'yasnippet)
(setq yas-indent-line 'fixed)

(require 'consult)
(require 'embark)
(require 'embark-consult)
(setq consult-narrow-key "<")

;; ============================================================================
;; 5. Tree-sitter ve dil modları (C/C++, CMake, GLSL, Python)
;; ============================================================================

(require 'treesit)
(add-to-list 'treesit-extra-load-path (locate-user-emacs-file "tree-sitter"))
(setq treesit-auto-install-grammar 'ask)

;; İleride `git' kurulup M-x treesit-install-language-grammar kullanılırsa hazır tarifler.
(dolist (recipe '((c      "https://github.com/tree-sitter/tree-sitter-c"
                   :commit "3aa2995549d5d8b26928e8d3fa2770fd4327414e")
                  (cpp    "https://github.com/tree-sitter/tree-sitter-cpp"
                   :commit "f41b4f66a42100be405f96bdc4ebc4a61095d3e8")
                  (python "https://github.com/tree-sitter/tree-sitter-python"
                   :commit "bffb65a8cfe4e46290331dfef0dbf0ef3679de11")
                  (cmake  "https://github.com/uyha/tree-sitter-cmake"
                   :commit "e409ae33f00e04cde30f2bcffb979caf1a33562a")))
  (add-to-list 'treesit-language-source-alist recipe t))

;; Gramer kuruluysa modern *-ts-mode modlarına yönlendir (yoksa klasik mod kullanılır).
(when (treesit-available-p)
  (dolist (pair '((c-mode c . c-ts-mode)
                  (c++-mode cpp . c++-ts-mode)
                  (python-mode python . python-ts-mode)
                  (cmake-mode cmake . cmake-ts-mode)))
    (let ((classic (nth 0 pair))
          (lang (nth 1 pair))
          (ts-mode (cdr (cdr pair))))
      (when (treesit-language-available-p lang)
        (add-to-list 'major-mode-remap-alist (cons classic ts-mode)))))
  ;; .h başlıkları C++ projesi için c++-ts-mode ile açılsın.
  (when (treesit-language-available-p 'cpp)
    (add-to-list 'major-mode-remap-alist '(c-or-c++-mode . c++-ts-mode))))

;; CMake: gramer kuruluysa cmake-ts-mode, değilse paketten gelen cmake-mode.
(require 'cmake-mode)
(when (and (treesit-available-p) (treesit-language-available-p 'cmake))
  (add-to-list 'auto-mode-alist '("\\.cmake\\'" . cmake-ts-mode)))

;;;###autoload
(defun my/install-tree-sitter-grammars ()
  "Eksik Tree-sitter gramerlerini kur (`git' ve C derleyicisi gerekli)."
  (interactive)
  (unless (executable-find "git")
    (user-error "Gramer kurulumu için `git' gerekli: sudo pacman -S git"))
  (dolist (lang '(c cpp python cmake))
    (if (treesit-language-available-p lang)
        (message "Tree-sitter grameri zaten kurulu: %s" lang)
      (message "Tree-sitter grameri kuruluyor: %s" lang)
      (treesit-install-language-grammar lang)))
  (message "Gramer kurulumu tamamlandı; etkili olması için Emacs'ı yeniden başlat."))

;; GLSL: kararlı klasik glsl-mode (glsl_analyzer LSP ile tamamlama/hover/format).
(autoload 'glsl-mode "glsl-mode" "GLSL shader major mode" t)
(dolist (ext '("vert" "frag" "geom" "tesc" "tese" "comp" "mesh" "task"
               "rgen" "rint" "rchit" "rahit" "rcall" "rmiss" "glsl"))
  (add-to-list 'auto-mode-alist (cons (format "\\.%s\\'" ext) 'glsl-mode)))

;; Kod stili: modern C/C++ stili (4 boşluk, tab yok, süslü parantez aynı satırda).
(defun my/c-style ()
  (c-set-style "k&r")
  (setq-local c-basic-offset 4
              indent-tabs-mode nil))
(add-hook 'c-mode-common-hook #'my/c-style)

(defun my/c-ts-style ()
  (setq-local c-ts-indent-offset 4
              indent-tabs-mode nil))
(add-hook 'c-ts-base-mode-hook #'my/c-ts-style)

(defun my/python-style ()
  (setq-local python-indent-offset 4
              indent-tabs-mode nil))
(add-hook 'python-base-mode-hook #'my/python-style)

;; Genel programlama modu ayarları
(defun my/prog-mode-setup ()
  (display-line-numbers-mode 1)
  (rainbow-delimiters-mode 1)
  (yas-minor-mode 1))
(add-hook 'prog-mode-hook #'my/prog-mode-setup)

;; ============================================================================
;; 6. Eglot (yerleşik LSP) ve sunucu ayarları
;; ============================================================================

(require 'eglot)
(setq eglot-autoshutdown t
      eglot-sync-connect 1
      eglot-send-changes-idle-time 0.5
      eglot-extend-to-xref t
      eldoc-echo-area-use-multiline-p nil
      eldoc-idle-delay 0.3
      flymake-no-changes-timeout 0.5)
(when (boundp 'eglot-events-buffer-config)
  (setq eglot-events-buffer-config '(:size 0 :format full)))

(defun my/eglot--mode-symbols (key)
  "eglot-server-programs anahtarından düz major-mode sembollerini çıkar."
  (cond ((symbolp key) (list key))
        ((keywordp (cadr key)) (list (car key)))
        ((listp key) key)
        (t nil)))

(defun my/eglot-set-server (modes contact)
  "MODES için Eglot sunucusunu doğrudan CONTACT olarak ayarla (liste seçim sorusu sormasın)."
  (let ((targets (my/eglot--mode-symbols modes)))
    (setq eglot-server-programs
          (cl-remove-if
           (lambda (entry)
             (seq-intersection targets (my/eglot--mode-symbols (car entry))))
           eglot-server-programs))
    (add-to-list 'eglot-server-programs (cons modes contact))))

(my/eglot-set-server
 '(c-mode c++-mode c-or-c++-mode c-ts-mode c++-ts-mode c-or-c++-ts-mode)
 (lambda (_interactive _project)
   (list (or (executable-find "clangd") "clangd")
         "--background-index"
         "--clang-tidy"
         "--completion-style=detailed"
         "--header-insertion=iwyu"
         "--function-arg-placeholders=true")))

(my/eglot-set-server
 '(python-mode python-ts-mode)
 (lambda (_interactive _project)
   (list (or (executable-find "basedpyright-langserver") "basedpyright-langserver")
         "--stdio")))

;; Not: PyPI'daki `cmake-language-server' (0.1.5) Python 3.14'te kaldırılan
;; `asyncio.get_child_watcher' nedeniyle açılışta çöküyor. Bunun yerine modern
;; ve aktif geliştirilen `neocmakelsp' (Rust) kullanıyoruz.
(my/eglot-set-server
 '(cmake-mode cmake-ts-mode)
 (lambda (_interactive _project)
   (list (or (executable-find "neocmakelsp") "neocmakelsp") "stdio")))

(my/eglot-set-server
 '(glsl-mode :language-id "glsl")
 (lambda (_interactive _project)
   (list (or (executable-find "glsl_analyzer") "glsl_analyzer"))))

;; Python tip kontrolü: günlük kullanım için "standard" (çok gürültücü "strict" değil).
;; basedpyright hem `basedpyright' hem `python' bölümlerini okur.
(setq eglot-workspace-configuration
      '(:basedpyright (:analysis (:typeCheckingMode "standard"
                                 :autoImportCompletions t
                                 :diagnosticMode "openFilesOnly"))
        :python (:analysis (:typeCheckingMode "standard"))))

;; Desteklenen modlarda dosya açılır açılmaz LSP başlasın.
;; (Emacs 31'in `eglot-ensure'ı bağlantıyı ilk komuta kadar `post-command-hook'ta
;; bekletir; biz dosya açılır açılmaz bağlanmasını ve sunucu yoksa hatayı
;; yumuşakça mesaja düşürmesini istiyoruz.)
(defun my/eglot-ensure ()
  "Proje için Eglot sunucusunu hemen başlat (zaten çalışıyorsa yeniden başlatma)."
  (when (and buffer-file-name (not (bound-and-true-p eglot--managed-mode)))
    (unless (eglot-current-server)
      (condition-case err
          (apply #'eglot--connect (eglot--guess-contact))
        (error
         (message "[Eglot] Sunucu başlatılamadı: %s" (error-message-string err)))))))

(dolist (hook '(c-mode-hook c++-mode-hook c-ts-mode-hook c++-ts-mode-hook
                python-mode-hook python-ts-mode-hook
                cmake-mode-hook cmake-ts-mode-hook
                glsl-mode-hook))
  (add-hook hook #'my/eglot-ensure))

;; ============================================================================
;; 7. Tuş atamaları (Standart Emacs tuşlarını bozmadan eklentiler)
;; ============================================================================

;; Arama, tamponlar, pano
(global-set-key (kbd "C-x b") #'consult-buffer)
(global-set-key (kbd "C-x 4 b") #'consult-buffer-other-window)
(global-set-key (kbd "C-c s") #'my/project-ripgrep)
(global-set-key (kbd "C-c S") #'consult-ripgrep)
(global-set-key (kbd "M-s r") #'consult-ripgrep)
(global-set-key (kbd "M-s l") #'consult-line)
(global-set-key (kbd "M-y") #'consult-yank-pop)
(define-key project-prefix-map (kbd "s") #'my/project-ripgrep)

;; Embark: noktanın üzerindeki/etrafındaki öğeye hızlı işlem (aksiyon menüsü)
(global-set-key (kbd "C-.") #'embark-act)
(global-set-key (kbd "C-;") #'embark-dwim)
(global-set-key (kbd "C-h B") #'embark-bindings)

;; Magit (git paketi kurulunca tam çalışır)
(global-set-key (kbd "C-x g") #'magit-status)
(global-set-key (kbd "C-x M-g") #'magit-dispatch)

;; Proje / CMake ön eki: C-c p
(global-set-key (kbd "C-c p") nil)
(define-prefix-command 'my/project-map)
(global-set-key (kbd "C-c p") my/project-map)
(define-key my/project-map (kbd "c") #'my/cmake-configure)
(define-key my/project-map (kbd "b") #'my/cmake-build)
(define-key my/project-map (kbd "r") #'my/cmake-run)
(define-key my/project-map (kbd "t") #'my/cmake-test)
(define-key my/project-map (kbd "d") #'my/cmake-debug)
(define-key my/project-map (kbd "m") #'my/project-compile)
(define-key my/project-map (kbd "s") #'my/project-ripgrep)
(when (fboundp 'project-kill-buffers)
  (define-key my/project-map (kbd "k") #'project-kill-buffers))
(global-set-key (kbd "C-c b") #'my/cmake-build)
(global-set-key (kbd "C-c f") #'my/format-buffer)

;; LSP / kod ön eki: C-c l  (M-. ve M-? yerleşik xref ile çalışır)
(define-prefix-command 'my/lsp-map)
(global-set-key (kbd "C-c l") my/lsp-map)
(define-key my/lsp-map (kbd "a") #'eglot-code-actions)
(define-key my/lsp-map (kbd "r") #'eglot-rename)
(define-key my/lsp-map (kbd "f") #'my/format-buffer)
(define-key my/lsp-map (kbd "d") #'eldoc-doc-buffer)
(define-key my/lsp-map (kbd "i") #'eglot-find-implementation)
(define-key my/lsp-map (kbd "t") #'eglot-find-typeDefinition)
(define-key my/lsp-map (kbd "o") #'eglot-code-action-organize-imports)
(define-key my/lsp-map (kbd "e") #'flymake-show-buffer-diagnostics)
(define-key my/lsp-map (kbd "n") #'flymake-goto-next-error)
(define-key my/lsp-map (kbd "p") #'flymake-goto-prev-error)
(define-key my/lsp-map (kbd "R") #'my/eglot-restart)

;; Ana ekran açılışta gelsin (Super+E ile dosya parametresi verilmeden açıldığında).
(setq initial-buffer-choice #'my/home--buffer)

;;; init.el ends here
