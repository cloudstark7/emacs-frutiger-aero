;;; my-home.el --- Frutiger Aero cam efektli ana ekran -*- lexical-binding: t; -*-

(require 'button)
(require 'cl-lib)
(require 'image)
(require 'project)
(require 'seq)

(declare-function consult-recent-file "consult")
(declare-function magit-status "magit")
(declare-function my/cmake-build "my-tools")
(declare-function my/cmake-configure "my-tools")

(defconst my/home-buffer-name "*Frutiger Aero*"
  "Ana ekran tampon adı.")

(defvar-local my/home--recent nil
  "Ana ekranda gösterilen son dosyalar listesi.")

(defcustom my/home-project-shortcut nil
  "Ana ekranda özel butonla açılacak proje dizini (ör. \"~/vulkan_engine\").
Nil ise buton gösterilmez."
  :type '(choice (const :tag "Gösterme" nil)
                 (directory :tag "Proje dizini"))
  :group 'convenience)

(defvar my/home-mode-map
  (let ((map (make-sparse-keymap)))
    (set-keymap-parent map special-mode-map)
    (define-key map (kbd "f") #'find-file)
    (define-key map (kbd "r") #'consult-recent-file)
    (define-key map (kbd "o") #'my/home-open-project)
    (define-key map (kbd "v") #'my/home-open-shortcut-project)
    (define-key map (kbd "b") #'my/cmake-build)
    (define-key map (kbd "c") #'my/cmake-configure)
    (define-key map (kbd "m") #'magit-status)
    (define-key map (kbd "e") (lambda () (interactive) (find-file user-init-file)))
    (define-key map (kbd "g") #'my/home-refresh)
    (define-key map (kbd "q") (lambda () (interactive) (kill-buffer (current-buffer))))
    map)
  "Frutiger Aero ana ekran tuş haritası.")

;; Rakam tuşlarını ilgili sıradaki dosyaya bağla.
(dotimes (i 5)
  (let ((n (1+ i)))
    (define-key my/home-mode-map (kbd (number-to-string n))
                (lambda () (interactive) (my/home-open-nth-recent n)))))

(defun my/home-open-nth-recent (n)
  "Ana ekrandaki N numaralı son dosyayı aç."
  (let ((file (nth (1- n) my/home--recent)))
    (if (and file (file-exists-p file))
        (find-file file)
      (user-error "Bu sıra numarasında son dosya yok"))))

(defun my/home-open-project (dir)
  "DIR dizinini proje olarak aç (dosya seçiciyle)."
  (interactive "DProje dizini: ")
  (let ((default-directory (file-name-as-directory (expand-file-name dir))))
    (condition-case nil
        (call-interactively #'project-find-file)
      (error (dired default-directory)))))

(defun my/home-open-shortcut-project ()
  "`my/home-project-shortcut' dizinini proje olarak aç."
  (interactive)
  (if (and my/home-project-shortcut
           (file-directory-p (expand-file-name my/home-project-shortcut)))
      (my/home-open-project my/home-project-shortcut)
    (user-error "Kısayol proje dizini ayarlı değil veya mevcut değil: %S"
                my/home-project-shortcut)))

(defconst my/home--svg
  "<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"540\" height=\"118\" viewBox=\"0 0 540 118\">
  <defs>
    <linearGradient id=\"glassBg\" x1=\"0\" y1=\"0\" x2=\"1\" y2=\"1\">
      <stop offset=\"0%\" stop-color=\"#ffffff\" stop-opacity=\"0.92\"/>
      <stop offset=\"100%\" stop-color=\"#c9f3ff\" stop-opacity=\"0.78\"/>
    </linearGradient>
    <radialGradient id=\"orbBlue\" cx=\"30%\" cy=\"25%\" r=\"75%\">
      <stop offset=\"0%\" stop-color=\"#ffffff\" stop-opacity=\"0.98\"/>
      <stop offset=\"22%\" stop-color=\"#b4f0ff\" stop-opacity=\"0.92\"/>
      <stop offset=\"62%\" stop-color=\"#22a7df\" stop-opacity=\"0.92\"/>
      <stop offset=\"92%\" stop-color=\"#075fc9\" stop-opacity=\"0.95\"/>
      <stop offset=\"100%\" stop-color=\"#b4f0ff\"/>
    </radialGradient>
    <radialGradient id=\"orbGreen\" cx=\"30%\" cy=\"25%\" r=\"75%\">
      <stop offset=\"0%\" stop-color=\"#ffffff\" stop-opacity=\"0.98\"/>
      <stop offset=\"24%\" stop-color=\"#e9ffd4\" stop-opacity=\"0.94\"/>
      <stop offset=\"60%\" stop-color=\"#8be45c\" stop-opacity=\"0.92\"/>
      <stop offset=\"95%\" stop-color=\"#37a832\"/>
    </radialGradient>
  </defs>
  <rect x=\"3\" y=\"4\" width=\"534\" height=\"110\" rx=\"28\" fill=\"url(#glassBg)\" stroke=\"#33ccff\" stroke-width=\"2\"/>
  <rect x=\"14\" y=\"10\" width=\"512\" height=\"30\" rx=\"15\" fill=\"#ffffff\" fill-opacity=\"0.55\"/>
  <circle cx=\"66\" cy=\"59\" r=\"34\" fill=\"url(#orbBlue)\"/>
  <ellipse cx=\"53\" cy=\"44\" rx=\"12\" ry=\"6\" transform=\"rotate(-25 53 44)\" fill=\"#ffffff\" fill-opacity=\"0.9\"/>
  <circle cx=\"114\" cy=\"76\" r=\"20\" fill=\"url(#orbGreen)\"/>
  <ellipse cx=\"107\" cy=\"69\" rx=\"7\" ry=\"3.5\" transform=\"rotate(-25 107 69)\" fill=\"#ffffff\" fill-opacity=\"0.9\"/>
  <circle cx=\"122\" cy=\"32\" r=\"10\" fill=\"url(#orbBlue)\"/>
  <circle cx=\"145\" cy=\"54\" r=\"5\" fill=\"#3ae8c4\" fill-opacity=\"0.85\"/>
  <text x=\"152\" y=\"56\" font-family=\"Fira Sans, sans-serif\" font-weight=\"bold\" font-size=\"31\" fill=\"#075fc9\">Frutiger Aero</text>
  <text x=\"154\" y=\"84\" font-family=\"Fira Sans, sans-serif\" font-size=\"14\" fill=\"#008f83\">Emacs  •  clear sky  ·  glass  ·  water  ·  grass</text>
</svg>"
  "Ana ekran için cam küreli SVG logosu.")

(defun my/home--insert-button (label key action &optional green)
  "Görünümü cam buton gibi olan tıklanabilir metin ekle."
  (insert-text-button
   (format "  %s  " label)
   'action (lambda (_btn) (funcall action))
   'follow-link t
   'face (if green 'frutiger-home-button-green 'frutiger-home-button)
   'mouse-face 'frutiger-home-button-hover
   'help-echo (format "[%s] ile de açabilirsin" key)))

(defun my/home--insert-gap (&optional n)
  (insert (make-string (or n 3) ?\s)))

(defun my/home--insert-section (title)
  (insert "\n")
  (insert (propertize title 'face 'frutiger-home-section))
  (insert "\n\n"))

(defun my/home-render ()
  "Ana ekran içeriğini yeniden çiz."
  (interactive)
  (let ((inhibit-read-only t)
        (line (line-number-at-pos)))
    (erase-buffer)
    (insert "\n\n")

    ;; Logo / başlık
    (insert "    ")
    (if (and (display-graphic-p) (image-type-available-p 'svg))
        (let ((img (create-image my/home--svg 'svg t)))
          (insert-image img))
      (insert (propertize "≈≈  FRUTIGER AERO  ≈≈" 'face 'frutiger-home-logo)))
    (insert "\n\n")
    (insert "      ")
    (insert (propertize "Gökyüzü, su ve cam ferahlığında sade Emacs çalışma alanı"
                        'face 'frutiger-home-subtitle))
    (insert "\n")

    ;; Başla
    (my/home--insert-section "  ▸  Başla")
    (insert "    ")
    (my/home--insert-button "Dosya Aç" "f" (lambda () (call-interactively #'find-file)))
    (my/home--insert-gap 4)
    (my/home--insert-button "Son Dosyalar" "r" (lambda () (call-interactively #'consult-recent-file)))
    (my/home--insert-gap 4)
    (my/home--insert-button "Proje Aç" "o" (lambda () (call-interactively #'my/home-open-project)))
    (insert "\n\n    ")
    (when my/home-project-shortcut
      (my/home--insert-button (file-name-nondirectory
                               (directory-file-name
                                (expand-file-name my/home-project-shortcut)))
                              "v" #'my/home-open-shortcut-project t)
      (my/home--insert-gap 4))
    (my/home--insert-button "Derle (CMake)" "b" (lambda () (call-interactively #'my/cmake-build)) t)
    (my/home--insert-gap 4)
    (my/home--insert-button "CMake Ayarla" "c" (lambda () (call-interactively #'my/cmake-configure)) t)
    (insert "\n\n    ")
    (my/home--insert-button "Magit" "m" (lambda () (call-interactively #'magit-status)))
    (my/home--insert-gap 4)
    (my/home--insert-button "init.el Düzenle" "e"
                            (lambda () (find-file user-init-file)))
    (my/home--insert-gap 4)
    (my/home--insert-button "Ekranı Yenile" "g" #'my/home-render)
    (insert "\n")

    ;; Son dosyalar
    (setq my/home--recent
          (cl-remove-if-not #'file-exists-p
                            (if (boundp 'recentf-list) recentf-list nil)))
    (when my/home--recent
      (my/home--insert-section "  ▸  Son Dosyalar (1-5 tuşlarıyla aç)"))
    (let ((i 0))
      (dolist (file (seq-take my/home--recent 5))
        (setq i (1+ i))
        (let ((f file))
          (insert (format "      "))
          (insert (propertize (format "%d" i) 'face 'frutiger-home-key))
          (insert "  ")
          (insert-text-button
           (propertize (file-name-nondirectory f) 'face 'frutiger-home-key)
           'action (lambda (_btn) (find-file f))
           'follow-link t
           'face 'frutiger-home-key
           'mouse-face 'frutiger-home-button-hover
           'help-echo f)
          (insert "   ")
          (insert (propertize (abbreviate-file-name (file-name-directory f))
                              'face 'frutiger-home-dim))
          (insert "\n"))))

    ;; Kısayol rehberi
    (my/home--insert-section "  ▸  Hızlı Kısayol Rehberi")
    (dolist (row '(("C-x C-f"      "Dosya aç")
                   ("C-c s"        "Projede rg ile ara")
                   ("C-x b"        "Tampon / proje değiştir (önizlemeli)")
                   ("C-c b"        "Projeyi derle (cmake --build)")
                   ("C-c p"        "Proje / CMake komutları menüsü")
                   ("C-c l"        "LSP komutları (a: kod aksiyonu, r: yeniden adlandır)")
                   ("M-."          "Tanıma git   (M-? : referanslar)")
                   ("C-c f"        "Biçimlendir (ruff / clangd / GLSL)")
                   ("C-x g"        "Magit (git kurulu olduktan sonra)")
                   ("C-."          "Seçili öğe üzerinde eylem (Embark)")))
      (insert (format "      %-14s  %s\n"
                      (propertize (car row) 'face 'frutiger-home-key)
                      (cdr row))))
    (insert "\n")

    (goto-char (point-min))
    (forward-line (1- (min line (line-number-at-pos (point-max)))))
    (setq buffer-read-only t)))

(define-derived-mode my/home-mode special-mode "AeroHome"
  "Frutiger Aero ana ekranı ana modu."
  (setq-local truncate-lines t)
  (setq-local cursor-type 'box)
  (setq-local buffer-read-only t))

(defun my/home-refresh ()
  "Ana ekranı yenile."
  (interactive)
  (my/home-render)
  (message "Ana ekran yenilendi"))

(defun my/home--buffer ()
  "Ana ekran tamponunu hazırla ve döndür (`initial-buffer-choice' için)."
  (let ((buf (get-buffer-create my/home-buffer-name)))
    (with-current-buffer buf
      (my/home-mode)
      (my/home-render)
      (goto-char (point-min))
      (when (fboundp 'forward-button)
        (forward-button 1)))
    buf))

;;;###autoload
(defun my/home-open ()
  "Frutiger Aero ana ekranını aç."
  (interactive)
  (switch-to-buffer (my/home--buffer)))

(provide 'my-home)
;;; my-home.el ends here
